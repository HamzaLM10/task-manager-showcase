import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/adaptive_page_layout.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/notification_bell_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/ticket_filter.dart';
import '../../domain/entities/ticket_request.dart';
import '../cubit/ticket_requests_cubit.dart';
import '../widgets/ticket_actions.dart';
import '../widgets/ticket_request_card.dart';
import '../widgets/ticket_sheets.dart';
import '../widgets/ticket_tabs.dart';

/// صفحة طلبات الموظفين: بحث وفلتر (الموظف ومصدر الطلب) وتبويبات
/// (الكل/المعلقة/المقبولة/المرفوضة)، وبطاقات فيها الموافقة والرفض مباشرة.
/// التنقل (رجوع، فتح التفاصيل، الإشعارات) يأتي من الـ router عبر callbacks.
class TicketRequestsPage extends StatelessWidget {
  const TicketRequestsPage({
    super.key,
    required this.onBack,
    required this.onOpenTicket,
    required this.onOpenNotifications,
    this.tabRequest,
    this.requestNonce,
  });

  final VoidCallback onBack;
  final ValueChanged<TicketRequest> onOpenTicket;
  final VoidCallback onOpenNotifications;

  /// حالة مطلوبة من الداشبورد: مفتاح API أو "all" أو null بلا طلب.
  /// [requestNonce] يتغيّر مع كل تنقّل حتى يُطبَّق ولو تكرر المفتاح.
  final String? tabRequest;
  final String? requestNonce;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    final tenant = auth.session.tenant;

    // ميزة ticket_requests غير مفعلة للشركة: لا نستدعي الـ API أصلاً.
    if (!tenant.hasFeature('ticket_requests')) {
      return const _UnavailableView();
    }

    return BlocProvider<TicketRequestsCubit>(
      create: (_) => getIt<TicketRequestsCubit>()..load(),
      child: _TicketRequestsView(
        canDecide: tenant.allowsWrites,
        onBack: onBack,
        onOpenTicket: onOpenTicket,
        onOpenNotifications: onOpenNotifications,
        tabRequest: tabRequest,
        requestNonce: requestNonce,
      ),
    );
  }
}

class _TicketRequestsView extends StatefulWidget {
  const _TicketRequestsView({
    required this.canDecide,
    required this.onBack,
    required this.onOpenTicket,
    required this.onOpenNotifications,
    required this.tabRequest,
    required this.requestNonce,
  });

  final bool canDecide;
  final VoidCallback onBack;
  final ValueChanged<TicketRequest> onOpenTicket;
  final VoidCallback onOpenNotifications;
  final String? tabRequest;
  final String? requestNonce;

  @override
  State<_TicketRequestsView> createState() => _TicketRequestsViewState();
}

class _TicketRequestsViewState extends State<_TicketRequestsView> {
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyTabRequest());
  }

  @override
  void didUpdateWidget(covariant _TicketRequestsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.requestNonce != widget.requestNonce) {
      _applyTabRequest();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// يطبّق الحالة القادمة من الداشبورد على التبويب.
  void _applyTabRequest() {
    final key = widget.tabRequest;
    if (!mounted || key == null) {
      return;
    }
    context.read<TicketRequestsCubit>().setTab(TicketTab.fromStatusKey(key));
  }

  void _onSearchChanged(String value) {
    // انتظار قصير حتى لا نرسل طلباً مع كل حرف.
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        context.read<TicketRequestsCubit>().setQuery(value);
      }
    });
  }

  Future<void> _openFilter() async {
    final cubit = context.read<TicketRequestsCubit>();
    final result = await showTicketFilterSheet(context, current: cubit.filter);
    if (result != null && mounted) {
      await cubit.setFilter(result);
    }
  }

  String _filterLabel(AppLocalizations l10n, TicketFilter filter) {
    if (filter.isEmpty) {
      return l10n.filterAll;
    }
    final name = filter.userName;
    if (name != null && name.isNotEmpty) {
      return name;
    }
    return switch (filter.scope) {
      TicketScope.created => l10n.ticketScopeCreated,
      TicketScope.assigned => l10n.ticketScopeAssigned,
      TicketScope.all => l10n.filterAll,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final cubit = context.read<TicketRequestsCubit>();
    final actions = TicketActions(review: cubit.review, assign: cubit.assign);

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 280,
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
            child: BlocConsumer<TicketRequestsCubit, TicketRequestsState>(
              listenWhen: (previous, current) {
                if (current is! TicketRequestsLoaded) {
                  return false;
                }
                final before = previous is TicketRequestsLoaded
                    ? previous.failureTick
                    : 0;
                return current.failureTick > before;
              },
              listener: (context, state) {
                if (state is TicketRequestsLoaded &&
                    state.refreshFailure != null) {
                  showFailure(context, state.refreshFailure!);
                }
              },
              builder: (context, state) {
                final loaded = state is TicketRequestsLoaded ? state : null;
                final filter = loaded?.filter ?? cubit.filter;

                return AdaptiveHeaderBody(
                  header: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screen,
                        AppSpacing.card,
                        AppSpacing.screen,
                        0,
                      ),
                      child: _Header(
                        title: l10n.ticketRequestsTitle,
                        subtitle: l10n.ticketRequestsSubtitle,
                        onBack: widget.onBack,
                        onBell: widget.onOpenNotifications,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screen,
                      ),
                      child: _SearchRow(
                        controller: _search,
                        onChanged: _onSearchChanged,
                        filterLabel: _filterLabel(l10n, filter),
                        filterActive: !filter.isEmpty,
                        onFilter: _openFilter,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screen,
                      ),
                      child: TicketTabs(
                        selected: loaded?.tab ?? cubit.tab,
                        onChanged: cubit.setTab,
                      ),
                    ),
                    if (loaded != null && loaded.isRefreshing)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: LinearProgressIndicator(
                          minHeight: 3,
                          color: colors.accent,
                          backgroundColor: colors.surface,
                        ),
                      ),
                    const SizedBox(height: 14),
                  ],
                  body: RefreshIndicator(
                        color: colors.primary,
                        backgroundColor: colors.surface,
                        onRefresh: () {
                          return state is TicketRequestsFailed
                              ? cubit.load()
                              : cubit.refresh();
                        },
                        child: _Body(
                          state: state,
                          hasQuery: _search.text.trim().isNotEmpty,
                          canDecide: widget.canDecide,
                          onRetry: cubit.load,
                          onOpen: widget.onOpenTicket,
                          onApprove: (ticket) => actions.approve(context, ticket),
                          onReject: (ticket) => actions.reject(context, ticket),
                        ),
                      ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.state,
    required this.hasQuery,
    required this.canDecide,
    required this.onRetry,
    required this.onOpen,
    required this.onApprove,
    required this.onReject,
  });

  final TicketRequestsState state;
  final bool hasQuery;
  final bool canDecide;
  final VoidCallback onRetry;
  final ValueChanged<TicketRequest> onOpen;
  final ValueChanged<TicketRequest> onApprove;
  final ValueChanged<TicketRequest> onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // كل الحالات داخل ListView قابل للتمرير حتى يعمل السحب للتحديث دائماً.
    return switch (state) {
      TicketRequestsLoading() => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [_CardsSkeleton()],
        ),
      TicketRequestsFailed(:final failure) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [ErrorRetryView(failure: failure, onRetry: onRetry)],
        ),
      TicketRequestsLoaded(:final visible, :final tab, :final filter)
          when visible.isEmpty =>
        ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            EmptyStateView(
              icon: Icons.inbox_outlined,
              message: hasQuery || !filter.isEmpty
                  ? l10n.ticketsNoResults
                  : switch (tab) {
                      TicketTab.all => l10n.ticketsEmpty,
                      TicketTab.pending => l10n.ticketsEmptyPending,
                      TicketTab.accepted => l10n.ticketsEmptyAccepted,
                      TicketTab.rejected => l10n.ticketsEmptyRejected,
                    },
            ),
          ],
        ),
      TicketRequestsLoaded(:final visible, :final busyId) => ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            0,
            AppSpacing.screen,
            28,
          ),
          itemCount: visible.length,
          separatorBuilder: (context, index) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final ticket = visible[index];
            return TicketRequestCard(
              key: ValueKey(ticket.id),
              ticket: ticket,
              canDecide: canDecide,
              busy: busyId == ticket.id,
              onOpen: () => onOpen(ticket),
              onApprove: () => onApprove(ticket),
              onReject: () => onReject(ticket),
            );
          },
        ),
    };
  }
}

class _CardsSkeleton extends StatelessWidget {
  const _CardsSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SkeletonPulse(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
        child: Column(
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: colors.border),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SkeletonBox(width: 110, height: 14),
                        SkeletonBox(width: 80, height: 26, radius: 13),
                      ],
                    ),
                    SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SkeletonBox(width: 150, height: 18),
                              SizedBox(height: 10),
                              SkeletonBox(height: 12),
                              SizedBox(height: 6),
                              SkeletonBox(width: 120, height: 12),
                            ],
                          ),
                        ),
                        SizedBox(width: 14),
                        SkeletonBox(width: 68, height: 68, circle: true),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        SkeletonBox(width: 88, height: 38, radius: 19),
                        SizedBox(width: 8),
                        SkeletonBox(width: 76, height: 38, radius: 19),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.onBack,
    required this.onBell,
  });

  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primaryText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.secondaryText,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        NotificationBellButton(onPressed: onBell),
      ],
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.controller,
    required this.onChanged,
    required this.filterLabel,
    required this.filterActive,
    required this.onFilter,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String filterLabel;
  final bool filterActive;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppRadius.input + 4);

    OutlineInputBorder border(Color color) {
      return OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color),
      );
    }

    final pillShape = RoundedRectangleBorder(
      borderRadius: radius,
      side: BorderSide(
        color: filterActive ? colors.accent : colors.inputBorder,
      ),
    );

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.searchTicketsHint,
              prefixIcon: Icon(
                Icons.search_rounded,
                color: colors.primaryText,
              ),
              filled: true,
              fillColor: colors.inputBackground,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              enabledBorder: border(colors.inputBorder),
              focusedBorder: border(colors.accent),
              border: border(colors.inputBorder),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Tooltip(
          message: l10n.ticketFilterTitle,
          child: Material(
            color: colors.inputBackground,
            shape: pillShape,
            child: InkWell(
              customBorder: pillShape,
              onTap: onFilter,
              child: Container(
                height: 54,
                constraints: const BoxConstraints(maxWidth: 140),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.filter_alt_rounded,
                      size: 22,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        filterLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 22,
                      color: colors.primaryText,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UnavailableView extends StatelessWidget {
  const _UnavailableView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screen),
            child: Text(
              l10n.featureUnavailable,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: colors.secondaryText),
            ),
          ),
        ),
      ),
    );
  }
}
