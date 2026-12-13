import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_l10n.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/notifications/unread_badge_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/tenant.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../cubit/dashboard_cubit.dart';
import '../../domain/entities/dashboard_statistics.dart';
import '../widgets/completion_card.dart';
import '../widgets/home_header.dart';
import '../widgets/home_skeleton.dart';
import '../widgets/stats_summary_card.dart';
import '../widgets/status_breakdown_card.dart';
import '../widgets/upcoming_tasks_section.dart';
import '../widgets/work_reports_card.dart';

/// الصفحة الرئيسية (الإحصائيات). التنقل إلى تبويب المهام وصفحة الأعضاء يأتي
/// من الـ router عبر [onViewAllTasks] و[onViewTeam] حتى لا تعتمد الـ feature
/// على الـ router.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.onViewAllTasks,
    required this.onViewTeam,
    required this.onViewProjects,
    required this.onViewTickets,
    required this.onOpenTask,
    required this.onOpenNotifications,
  });

  final VoidCallback onViewAllTasks;
  final VoidCallback onViewTeam;
  final ValueChanged<String?> onViewProjects;

  /// يفتح طلبات الموظفين بحالة مطلوبة (null = الكل).
  final ValueChanged<String?> onViewTickets;

  /// يفتح تفاصيل مهمة من "المهام القادمة" (التنقل من الـ router).
  final ValueChanged<int> onOpenTask;

  /// يفتح صفحة الإشعارات (التنقل من الـ router).
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    final user = auth.session.user;
    final tenant = auth.session.tenant;

    // ميزة dashboard غير مفعلة للشركة: لا نستدعي الـ API أصلاً.
    if (!tenant.hasFeature('dashboard')) {
      return _UnavailableView(
        user: user,
        onOpenNotifications: onOpenNotifications,
      );
    }

    return BlocProvider<DashboardCubit>(
      create: (_) => getIt<DashboardCubit>()..load(),
      child: _HomeView(
        user: user,
        tenant: tenant,
        onViewAllTasks: onViewAllTasks,
        onViewTeam: onViewTeam,
        onViewProjects: onViewProjects,
        onViewTickets: onViewTickets,
        onOpenTask: onOpenTask,
        onOpenNotifications: onOpenNotifications,
      ),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({
    required this.user,
    required this.tenant,
    required this.onViewAllTasks,
    required this.onViewTeam,
    required this.onViewProjects,
    required this.onViewTickets,
    required this.onOpenTask,
    required this.onOpenNotifications,
  });

  final User user;
  final Tenant tenant;
  final VoidCallback onViewAllTasks;
  final VoidCallback onViewTeam;
  final ValueChanged<String?> onViewProjects;

  /// يفتح طلبات الموظفين بحالة مطلوبة (null = الكل).
  final ValueChanged<String?> onViewTickets;
  final ValueChanged<int> onOpenTask;
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 300,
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
            child: BlocConsumer<DashboardCubit, DashboardState>(
              listenWhen: (previous, current) {
                if (current is! DashboardLoaded) {
                  return false;
                }
                final before = previous is DashboardLoaded
                    ? previous.failureTick
                    : 0;
                return current.failureTick > before;
              },
              listener: (context, state) {
                if (state is DashboardLoaded && state.refreshFailure != null) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(state.refreshFailure!.localized(l10n)),
                      ),
                    );
                }
              },
              builder: (context, state) {
                // العدّاد المشترك (يتحدث بعد القراءة ووصول الإشعارات).
                final unread = context.watch<UnreadBadgeCubit>().state;
                final header = HomeHeader(
                  name: user.name,
                  avatarUrl: user.avatarUrl,
                  unreadCount: unread,
                  onNotificationsPressed: onOpenNotifications,
                );

                return RefreshIndicator(
                  color: colors.primary,
                  backgroundColor: colors.surface,
                  onRefresh: () {
                    final cubit = context.read<DashboardCubit>();
                    return state is DashboardFailed
                        ? cubit.load()
                        : cubit.refresh();
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      AppSpacing.card,
                      AppSpacing.screen,
                      AppSpacing.section + 8,
                    ),
                    children: [
                      header,
                      const SizedBox(height: AppSpacing.section),
                      ..._body(context, state, l10n),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    DashboardState state,
    AppLocalizations l10n,
  ) {
    return switch (state) {
      DashboardLoading() => const [HomeSkeleton()],
      DashboardFailed(:final failure) => [
        _ErrorBlock(
          failure: failure,
          onRetry: () => context.read<DashboardCubit>().load(),
        ),
      ],
      DashboardLoaded() => _loadedBody(context, state, l10n),
    };
  }

  List<Widget> _loadedBody(
    BuildContext context,
    DashboardLoaded state,
    AppLocalizations l10n,
  ) {
    final colors = context.colors;
    final stats = state.statistics;
    const gap = SizedBox(height: AppSpacing.section - 8);

    final showTasks = tenant.hasFeature('tasks');
    final showProjects = tenant.hasFeature('projects');
    final showTickets = tenant.hasFeature('ticket_requests');
    final showReports = tenant.hasFeature('work_reports');

    return [
      if (state.isRefreshing) ...[
        LinearProgressIndicator(
          minHeight: 3,
          color: colors.accent,
          backgroundColor: colors.surface,
        ),
        const SizedBox(height: 12),
      ],
      StatsSummaryCard(
        statistics: stats,
        onEmployeesTap: onViewTeam,
        onProjectsTap: showProjects ? () => onViewProjects(null) : null,
      ),
      if (showTasks) ...[
        gap,
        CompletionCard(tasks: stats.tasks),
        const SizedBox(height: AppSpacing.section),
        UpcomingTasksSection(
          tasks: state.upcomingTasks,
          onViewAll: onViewAllTasks,
          onOpenTask: onOpenTask,
        ),
        const SizedBox(height: AppSpacing.section),
        StatusBreakdownCard(
          title: l10n.tasksSectionTitle,
          icon: Icons.check_box_rounded,
          iconColor: colors.success,
          total: stats.tasks.total,
          banner: stats.tasks.overdue > 0
              ? StatusBanner(
                  text: l10n.overdueTasksBanner(stats.tasks.overdue),
                  color: colors.danger,
                  icon: Icons.warning_amber_rounded,
                )
              : StatusBanner(
                  text: l10n.allTasksOnTime,
                  color: colors.success,
                  icon: Icons.check_circle_outline_rounded,
                ),
          rows: _workStatusRows(l10n, colors, stats.tasks.countOf),
        ),
      ],
      if (showProjects) ...[
        gap,
        StatusBreakdownCard(
          title: l10n.projectsSectionTitle,
          icon: Icons.folder_rounded,
          iconColor: colors.accent,
          total: stats.projects.total,
          onTap: () => onViewProjects(null),
          rows: _workStatusRows(
            l10n,
            colors,
            stats.projects.countOf,
            onStatusTap: onViewProjects,
          ),
        ),
      ],
      if (showTickets) ...[
        gap,
        StatusBreakdownCard(
          title: l10n.ticketRequestsTitle,
          icon: Icons.inbox_rounded,
          iconColor: colors.info,
          total: stats.ticketRequests.total,
          onTap: () => onViewTickets(null),
          rows: [
            StatusRowData(
              label: l10n.ticketPending,
              color: colors.warning,
              count: stats.ticketRequests.countOf(StatusKeys.ticketPending),
              onTap: () => onViewTickets(StatusKeys.ticketPending),
            ),
            StatusRowData(
              label: l10n.ticketApproved,
              color: colors.success,
              count: stats.ticketRequests.countOf(StatusKeys.ticketApproved),
              onTap: () => onViewTickets(StatusKeys.ticketApproved),
            ),
            StatusRowData(
              label: l10n.ticketRejected,
              color: colors.danger,
              count: stats.ticketRequests.countOf(StatusKeys.ticketRejected),
              onTap: () => onViewTickets(StatusKeys.ticketRejected),
            ),
            StatusRowData(
              label: l10n.ticketInProgress,
              color: colors.info,
              count: stats.ticketRequests.countOf(StatusKeys.ticketInProgress),
              onTap: () => onViewTickets(StatusKeys.ticketInProgress),
            ),
            StatusRowData(
              label: l10n.ticketCompleted,
              color: colors.primary,
              count: stats.ticketRequests.countOf(StatusKeys.ticketCompleted),
              onTap: () => onViewTickets(StatusKeys.ticketCompleted),
            ),
          ],
        ),
      ],
      if (showReports) ...[gap, WorkReportsCard(reports: stats.workReports)],
      const SizedBox(height: AppSpacing.card),
      Center(
        child: Text(
          l10n.lastUpdated(
            (state.isFromCache
                    ? DateFormat.MMMd(
                        Localizations.localeOf(context).toString(),
                      ).add_jm()
                    : DateFormat.jm(Localizations.localeOf(context).toString()))
                .format(state.cachedAt ?? stats.generatedAt),
          ),
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ),
    ];
  }

  static List<StatusRowData> _workStatusRows(
    AppLocalizations l10n,
    AppColorTokens colors,
    int Function(String status) countOf, {
    ValueChanged<String>? onStatusTap,
  }) {
    return [
      StatusRowData(
        label: l10n.statusNotStarted,
        color: colors.warning,
        count: countOf(StatusKeys.notStarted),
        onTap: onStatusTap == null
            ? null
            : () => onStatusTap(StatusKeys.notStarted),
      ),
      StatusRowData(
        label: l10n.statusInProgress,
        color: colors.info,
        count: countOf(StatusKeys.inProgress),
        onTap: onStatusTap == null
            ? null
            : () => onStatusTap(StatusKeys.inProgress),
      ),
      StatusRowData(
        label: l10n.statusBlocked,
        color: colors.danger,
        count: countOf(StatusKeys.blocked),
        onTap: onStatusTap == null
            ? null
            : () => onStatusTap(StatusKeys.blocked),
      ),
      StatusRowData(
        label: l10n.statusCompleted,
        color: colors.success,
        count: countOf(StatusKeys.completed),
        onTap: onStatusTap == null
            ? null
            : () => onStatusTap(StatusKeys.completed),
      ),
    ];
  }

}

class _ErrorBlock extends StatelessWidget {
  const _ErrorBlock({required this.failure, required this.onRetry});

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(Icons.cloud_off_rounded, size: 56, color: colors.secondaryText),
          const SizedBox(height: 16),
          Text(
            failure.localized(l10n),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: colors.secondaryText),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 200,
            child: FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.retry),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnavailableView extends StatelessWidget {
  const _UnavailableView({
    required this.user,
    required this.onOpenNotifications,
  });

  final User user;
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(
                name: user.name,
                avatarUrl: user.avatarUrl,
                unreadCount: context.watch<UnreadBadgeCubit>().state,
                onNotificationsPressed: onOpenNotifications,
              ),
              Expanded(
                child: Center(
                  child: Text(
                    l10n.featureUnavailable,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: colors.secondaryText),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
