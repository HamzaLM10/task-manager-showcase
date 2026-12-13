import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/ticket_request.dart';
import '../cubit/ticket_details_cubit.dart';
import '../widgets/ticket_actions.dart';
import '../widgets/ticket_buttons.dart';
import '../widgets/ticket_visuals.dart';

/// تفاصيل طلب موظف: الحالة والوصف ومقدّم الطلب والمراجعة والمسؤولون، مع
/// شريط قرارات عائم (موافقة/رفض/إسناد). تبدأ من نسخة القائمة [initial] إن
/// وُجدت ثم تحدّث من السيرفر.
class TicketRequestDetailsPage extends StatelessWidget {
  const TicketRequestDetailsPage({
    super.key,
    required this.ticketId,
    required this.onBack,
    this.initial,
  });

  final int ticketId;
  final TicketRequest? initial;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    final tenant = auth.session.tenant;
    if (!tenant.hasFeature('ticket_requests')) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Text(AppLocalizations.of(context)!.featureUnavailable),
          ),
        ),
      );
    }

    return BlocProvider<TicketDetailsCubit>(
      create: (_) => getIt<TicketDetailsCubit>(
        param1: ticketId,
        param2: initial,
      )..load(),
      child: _DetailsView(canDecide: tenant.allowsWrites, onBack: onBack),
    );
  }
}

class _DetailsView extends StatelessWidget {
  const _DetailsView({required this.canDecide, required this.onBack});

  final bool canDecide;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final cubit = context.read<TicketDetailsCubit>();
    final actions = TicketActions(review: cubit.review, assign: cubit.assign);

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 240,
            child: IgnorePointer(
              child: CustomPaint(
                painter: HomeWavesPainter(
                  primaryColor: colors.accent.withValues(
                    alpha: isDark ? 0.10 : 0.22,
                  ),
                  secondaryColor: colors.surfaceElevated.withValues(
                    alpha: isDark ? 0.35 : 0.40,
                  ),
                  mirror: !isRtl,
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: BlocBuilder<TicketDetailsCubit, TicketDetailsState>(
              builder: (context, state) {
                final ticket = state.ticket;
                final showBar = canDecide &&
                    ticket != null &&
                    (ticket.isPending || ticket.canAssign);

                return Stack(
                  children: [
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screen,
                            AppSpacing.card,
                            AppSpacing.screen,
                            0,
                          ),
                          child: _TopBar(
                            title: l10n.ticketDetailsTitle,
                            onBack: onBack,
                          ),
                        ),
                        if (state.isRefreshing && ticket != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              color: colors.accent,
                              backgroundColor: colors.surface,
                            ),
                          ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: RefreshIndicator(
                            color: colors.primary,
                            backgroundColor: colors.surface,
                            onRefresh: cubit.load,
                            child: _content(context, state, showBar),
                          ),
                        ),
                      ],
                    ),
                    if (showBar && ticket != null)
                      PositionedDirectional(
                        start: AppSpacing.screen,
                        end: AppSpacing.screen,
                        bottom: 12,
                        child: _ActionsBar(
                          ticket: ticket,
                          busy: state.isActing,
                          onApprove: () => actions.approve(context, ticket),
                          onReject: () => actions.reject(context, ticket),
                          onAssign: () => actions.assignTo(context, ticket),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, TicketDetailsState state, bool showBar) {
    final ticket = state.ticket;
    if (ticket == null) {
      final failure = state.failure;
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (failure != null)
            ErrorRetryView(
              failure: failure,
              onRetry: context.read<TicketDetailsCubit>().load,
            )
          else
            const _DetailsSkeleton(),
        ],
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        showBar ? 104 : AppSpacing.section,
      ),
      children: [
        _HeroCard(ticket: ticket),
        const SizedBox(height: AppSpacing.card),
        _DescriptionCard(ticket: ticket),
        const SizedBox(height: AppSpacing.card),
        _RequesterCard(ticket: ticket),
        if (ticket.reviewer != null ||
            ticket.reviewedAt != null ||
            ticket.rejectionReason != null) ...[
          const SizedBox(height: AppSpacing.card),
          _ReviewCard(ticket: ticket),
        ],
        const SizedBox(height: AppSpacing.card),
        _AssigneesCard(ticket: ticket),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Tooltip(
          message: MaterialLocalizations.of(context).backButtonTooltip,
          child: Material(
            color: colors.surface,
            shape: CircleBorder(side: BorderSide(color: colors.border)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: SizedBox(
                width: 46,
                height: 46,
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: colors.primaryText,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primaryText,
                ),
          ),
        ),
        // يوازن عرض زر الرجوع ليبقى العنوان في المنتصف.
        const SizedBox(width: 46),
      ],
    );
  }
}

/// حاوية قسم: بطاقة بحدّ وعنوان صغير بأيقونة.
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.icon, required this.child});

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card + 6),
      side: BorderSide(color: colors.border),
    );

    return Material(
      color: colors.surface,
      shape: shape,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: colors.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      color: colors.secondaryText,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.ticket});

  final TicketRequest ticket;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final date = ticketDateLabel(context, ticket.createdAt);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(26),
      side: BorderSide(
        color: ticket.isPending
            ? colors.accent.withValues(alpha: 0.6)
            : colors.border,
      ),
    );

    return Material(
      color: colors.surface,
      shape: shape,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TicketKindIcon(kind: detectTicketKind(ticket), size: 64),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TicketStatusBadge(status: ticket.status, large: true),
                      if (date.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_month_outlined,
                              size: 18,
                              color: colors.secondaryText,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              date,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colors.secondaryText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              ticket.title,
              style: textTheme.headlineSmall?.copyWith(
                color: colors.primaryText,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({required this.ticket});

  final TicketRequest ticket;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final text = ticket.description.trim();

    return _SectionCard(
      title: l10n.ticketDescriptionTitle,
      icon: Icons.notes_rounded,
      child: Text(
        text.isEmpty ? l10n.ticketNoDescription : text,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: text.isEmpty ? colors.secondaryText : colors.primaryText,
              height: 1.55,
            ),
      ),
    );
  }
}

/// صف شخص: صورة واسم ومسمى.
class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.person, this.trailing});

  final TicketPerson person;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        MemberAvatar(name: person.name, url: person.avatarUrl, size: 42),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                person.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  color: colors.primaryText,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (person.positionName != null)
                Text(
                  person.positionName!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colors.secondaryText),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.secondaryText,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RequesterCard extends StatelessWidget {
  const _RequesterCard({required this.ticket});

  final TicketRequest ticket;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final requester = ticket.requester;
    final submitted = ticketDateTimeLabel(context, ticket.createdAt);

    return _SectionCard(
      title: l10n.ticketRequester,
      icon: Icons.person_outline_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (requester != null)
            _PersonRow(person: requester)
          else
            Text(
              l10n.ticketUnknownRequester,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.colors.secondaryText,
                  ),
            ),
          if (submitted.isNotEmpty)
            _InfoLine(
              icon: Icons.schedule_rounded,
              text: '${l10n.ticketSubmittedOn}: $submitted',
            ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.ticket});

  final TicketRequest ticket;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final reviewer = ticket.reviewer;
    final reviewedAt = ticketDateTimeLabel(context, ticket.reviewedAt);
    final reason = ticket.rejectionReason;

    return _SectionCard(
      title: l10n.ticketReviewedBy,
      icon: Icons.fact_check_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (reviewer != null) _PersonRow(person: reviewer),
          if (reviewedAt.isNotEmpty)
            _InfoLine(
              icon: Icons.event_available_outlined,
              text: '${l10n.ticketReviewedOn}: $reviewedAt',
            ),
          if (reason != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.danger.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadius.input),
                border: Border.all(color: colors.danger.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.ticketRejectionReason,
                    style: textTheme.labelLarge?.copyWith(
                      color: colors.danger,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reason,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.primaryText,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AssigneesCard extends StatelessWidget {
  const _AssigneesCard({required this.ticket});

  final TicketRequest ticket;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final note = ticket.assignmentNote;

    return _SectionCard(
      title: l10n.ticketAssigneesTitle,
      icon: Icons.groups_2_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ticket.assignees.isEmpty)
            Text(
              l10n.ticketNoAssignees,
              style: textTheme.bodyMedium?.copyWith(color: colors.secondaryText),
            )
          else
            for (var i = 0; i < ticket.assignees.length; i++) ...[
              if (i > 0) ...[
                const SizedBox(height: 10),
                Divider(height: 1, color: colors.divider),
                const SizedBox(height: 10),
              ],
              _AssigneeTile(assignee: ticket.assignees[i]),
            ],
          if (note != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.input),
                border: Border.all(color: colors.accent.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.ticketAssignmentNote,
                    style: textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    note,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.primaryText,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AssigneeTile extends StatelessWidget {
  const _AssigneeTile({required this.assignee});

  final TicketAssignee assignee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final status = assignee.status;
    final note = assignee.completionNote;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PersonRow(
          person: assignee.person,
          trailing: status == null || status == TicketStatus.unknown
              ? null
              : TicketStatusBadge(status: status),
        ),
        if (note != null) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 54),
            child: Text(
              '${l10n.ticketCompletionNote}: $note',
              style: textTheme.bodySmall?.copyWith(
                color: colors.secondaryText,
                height: 1.4,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// شريط القرارات العائم: للمعلّق موافقة ورفض فقط، وللمقبول إسناد/تعديل
/// المسؤولين فقط.
class _ActionsBar extends StatelessWidget {
  const _ActionsBar({
    required this.ticket,
    required this.busy,
    required this.onApprove,
    required this.onReject,
    required this.onAssign,
  });

  final TicketRequest ticket;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    final List<Widget> children;
    if (ticket.isPending) {
      children = [
        Expanded(
          child: TicketButton(
            label: l10n.ticketApprove,
            icon: Icons.check_rounded,
            filled: true,
            height: 46,
            loading: busy,
            onPressed: busy ? null : onApprove,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TicketButton(
            label: l10n.ticketReject,
            icon: Icons.close_rounded,
            tone: TicketButtonTone.danger,
            height: 46,
            onPressed: busy ? null : onReject,
          ),
        ),
      ];
    } else {
      children = [
        Expanded(
          child: TicketButton(
            label: ticket.assignees.isEmpty
                ? l10n.ticketManageAssignees
                : l10n.ticketEditAssignees,
            icon: Icons.person_add_alt_1_rounded,
            filled: true,
            height: 46,
            loading: busy,
            onPressed: busy ? null : onAssign,
          ),
        ),
      ];
    }

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(children: children),
    );
  }
}

class _DetailsSkeleton extends StatelessWidget {
  const _DetailsSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget card(double height) => Container(
          height: height,
          margin: const EdgeInsets.only(bottom: AppSpacing.card),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: colors.border),
          ),
        );

    return SkeletonPulse(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
        child: Column(children: [card(150), card(120), card(100)]),
      ),
    );
  }
}
