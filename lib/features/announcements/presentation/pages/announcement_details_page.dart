import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/action_buttons.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/announcement.dart';
import '../cubit/announcement_details_cubit.dart';
import '../cubit/announcement_details_state.dart';
import '../widgets/announcement_visuals.dart';

enum _ReadFilter { all, read, unread }

/// تفاصيل تعميم: النص كاملاً، تقدّم القراءة، وقائمة المستلمين بحالة قراءة
/// كل منهم. التعديل (عنوان ونص فقط) والحذف لمن يملك الكتابة.
class AnnouncementDetailsPage extends StatelessWidget {
  const AnnouncementDetailsPage({
    super.key,
    required this.announcementId,
    required this.initial,
    required this.onEdit,
  });

  final int announcementId;

  /// نسخة القائمة تُعرض فوراً؛ null عند الفتح من رابط مباشر.
  final Announcement? initial;
  final void Function(Announcement announcement) onEdit;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    return BlocProvider<AnnouncementDetailsCubit>(
      create: (_) => getIt<AnnouncementDetailsCubit>(
        param1: announcementId,
        param2: initial,
      )..load(),
      child: _DetailsView(
        canManage: auth.session.tenant.allowsWrites,
        onEdit: onEdit,
      ),
    );
  }
}

class _DetailsView extends StatefulWidget {
  const _DetailsView({required this.canManage, required this.onEdit});

  final bool canManage;
  final void Function(Announcement announcement) onEdit;

  @override
  State<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends State<_DetailsView> {
  _ReadFilter _filter = _ReadFilter.all;

  Future<void> _delete(Announcement announcement) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<AnnouncementDetailsCubit>();
    final confirmed = await confirmDialog(
      context,
      title: l10n.announcementDeleteTitle,
      body: l10n.announcementDeleteBody(announcement.title),
      confirmLabel: l10n.delete,
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final failure = await cubit.delete();
    if (!mounted) {
      return;
    }
    if (failure != null) {
      showFailure(context, failure);
      return;
    }
    showMessage(context, l10n.announcementDeleted);
    if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final state = context.watch<AnnouncementDetailsCubit>().state;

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
                  primaryColor:
                      colors.accent.withValues(alpha: isDark ? 0.10 : 0.22),
                  secondaryColor: colors.surfaceElevated
                      .withValues(alpha: isDark ? 0.35 : 0.40),
                  mirror: !isRtl,
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.card,
                    AppSpacing.screen,
                    0,
                  ),
                  child: Row(
                    children: [
                      Material(
                        color: colors.surface,
                        shape: CircleBorder(
                          side: BorderSide(color: colors.border),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            if (context.canPop()) {
                              context.pop();
                            }
                          },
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
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          l10n.announcementDetailsTitle,
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: switch (state) {
                    AnnouncementDetailsLoading() => const SingleChildScrollView(
                        child: RowsSkeleton(),
                      ),
                    AnnouncementDetailsFailed(:final failure) =>
                      SingleChildScrollView(
                        child: ErrorRetryView(
                          failure: failure,
                          onRetry: () =>
                              context.read<AnnouncementDetailsCubit>().load(),
                        ),
                      ),
                    final AnnouncementDetailsLoaded loaded => _content(loaded),
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(AnnouncementDetailsLoaded data) {
    final announcement = data.announcement;

    return RefreshIndicator(
      onRefresh: () => context.read<AnnouncementDetailsCubit>().load(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          4,
          AppSpacing.screen,
          32,
        ),
        children: [
          _HeaderCard(announcement: announcement),
          const SizedBox(height: AppSpacing.card),
          _BodyCard(body: announcement.body),
          const SizedBox(height: AppSpacing.card),
          _RecipientsCard(
            data: data,
            filter: _filter,
            onFilter: (value) => setState(() => _filter = value),
            onRetry: () => context.read<AnnouncementDetailsCubit>().load(),
          ),
          if (widget.canManage) ...[
            const SizedBox(height: AppSpacing.section),
            SizedBox(
              width: double.infinity,
              child: OutlinedActionButton(
                label: l10n(context).announcementEdit,
                icon: Icons.edit_rounded,
                onPressed: () => widget.onEdit(announcement),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => _delete(announcement),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.danger,
              ),
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(l10n(context).announcementDelete),
            ),
          ],
        ],
      ),
    );
  }

  AppLocalizations l10n(BuildContext context) => AppLocalizations.of(context)!;
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.announcement});

  final Announcement announcement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.card + 4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [colors.accent, colors.primary],
                  ),
                ),
                child: Icon(
                  Icons.campaign_rounded,
                  size: 30,
                  color: colors.onPrimary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  announcement.title,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Chip(
                icon: audienceIcon(announcement.audience),
                label: audienceLabel(l10n, announcement),
                color: colors.success,
              ),
              _Chip(
                icon: Icons.schedule_rounded,
                label: formatAnnouncementDate(context, announcement.createdAt),
                color: colors.secondaryText,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyCard extends StatelessWidget {
  const _BodyCard({required this.body});

  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.card + 4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        border: Border.all(color: colors.border),
      ),
      child: SelectableText(
        body,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: colors.primaryText,
              height: 1.7,
            ),
      ),
    );
  }
}

class _RecipientsCard extends StatelessWidget {
  const _RecipientsCard({
    required this.data,
    required this.filter,
    required this.onFilter,
    required this.onRetry,
  });

  final AnnouncementDetailsLoaded data;
  final _ReadFilter filter;
  final ValueChanged<_ReadFilter> onFilter;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final recipients = data.recipients;

    Widget body;
    if (recipients == null) {
      body = data.recipientsFailure != null
          ? Row(
              children: [
                Icon(Icons.error_outline_rounded,
                    color: colors.danger, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.announcementRecipientsFailed,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
                ),
                TextButton(onPressed: onRetry, child: Text(l10n.retry)),
              ],
            )
          : const SkeletonPulse(
              child: Column(
                children: [
                  SkeletonBox(height: 48),
                  SizedBox(height: 10),
                  SkeletonBox(height: 48),
                ],
              ),
            );
    } else {
      final readCount = recipients.where((r) => r.hasRead).length;
      final total = recipients.length;
      final shown = [
        for (final r in recipients)
          if (filter == _ReadFilter.all ||
              (filter == _ReadFilter.read && r.hasRead) ||
              (filter == _ReadFilter.unread && !r.hasRead))
            r,
      ];
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.announcementReadProgress(readCount, total),
            style: textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              minHeight: 6,
              value: total == 0 ? 0.0 : readCount / total,
              backgroundColor: colors.surfaceElevated.withValues(alpha: 0.6),
              color: colors.success,
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterPill(
                  label: l10n.announcementTabAll,
                  selected: filter == _ReadFilter.all,
                  onTap: () => onFilter(_ReadFilter.all),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: l10n.announcementTabRead,
                  selected: filter == _ReadFilter.read,
                  onTap: () => onFilter(_ReadFilter.read),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: l10n.announcementTabUnread,
                  selected: filter == _ReadFilter.unread,
                  onTap: () => onFilter(_ReadFilter.unread),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                l10n.announcementNoRecipients,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.secondaryText,
                ),
              ),
            )
          else
            for (final r in shown) _RecipientRow(recipient: r),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.card + 2),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.announcementRecipientsTitle,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.primaryText,
            ),
          ),
          const SizedBox(height: 12),
          body,
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected
          ? colors.primary
          : colors.surfaceElevated.withValues(alpha: 0.5),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: selected ? colors.onPrimary : colors.primaryText,
                ),
          ),
        ),
      ),
    );
  }
}

class _RecipientRow extends StatelessWidget {
  const _RecipientRow({required this.recipient});

  final AnnouncementRecipient recipient;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final position = recipient.positionName;
    final read = recipient.hasRead;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          MemberAvatar(
            name: recipient.name,
            url: recipient.avatarUrl,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipient.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primaryText,
                  ),
                ),
                if (position != null && position.isNotEmpty)
                  Text(
                    position,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            read ? Icons.check_circle_rounded : Icons.schedule_rounded,
            size: 18,
            color: read ? colors.success : colors.secondaryText,
          ),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: Text(
              read
                  ? formatAnnouncementDate(context, recipient.readAt)
                  : l10n.announcementNotRead,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                color: read ? colors.success : colors.secondaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
