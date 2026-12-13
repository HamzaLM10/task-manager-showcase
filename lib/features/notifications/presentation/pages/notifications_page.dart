import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/app_notification.dart';
import '../cubit/notifications_cubit.dart';
import '../widgets/notification_filter_tabs.dart';
import '../widgets/notification_tile.dart';

/// صفحة الإشعارات: كاش أولاً ثم السيرفر، تبويبات (الكل/غير المقروء/المقروء)
/// محلية على ما حُمّل، تحميل صفحات إضافية عند نهاية القائمة، وتعليم مقروء
/// بالضغط أو دفعة واحدة. التنقل (رجوع، فتح مهمة، فتح مشروع) يأتي من الـ
/// router عبر callbacks.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({
    super.key,
    required this.onBack,
    required this.onOpenTask,
    required this.onOpenProject,
    required this.onOpenTicket,
  });

  final VoidCallback onBack;
  final ValueChanged<int> onOpenTask;
  final ValueChanged<int> onOpenProject;

  /// يفتح طلبات الموظفين (أو الطلب نفسه إن عُرف رقمه).
  final ValueChanged<int?> onOpenTicket;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NotificationsCubit>(
      create: (_) => getIt<NotificationsCubit>()..load(),
      child: _NotificationsView(
        onBack: onBack,
        onOpenTask: onOpenTask,
        onOpenProject: onOpenProject,
        onOpenTicket: onOpenTicket,
      ),
    );
  }
}

class _NotificationsView extends StatefulWidget {
  const _NotificationsView({
    required this.onBack,
    required this.onOpenTask,
    required this.onOpenProject,
    required this.onOpenTicket,
  });

  final VoidCallback onBack;
  final ValueChanged<int> onOpenTask;
  final ValueChanged<int> onOpenProject;

  /// يفتح طلبات الموظفين (أو الطلب نفسه إن عُرف رقمه).
  final ValueChanged<int?> onOpenTicket;

  @override
  State<_NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<_NotificationsView> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_maybeLoadMore)
      ..dispose();
    super.dispose();
  }

  /// يطلب الصفحة التالية قرب نهاية القائمة، أو إن كانت القائمة المفلترة أقصر
  /// من الشاشة (فلا يحدث تمرير أصلاً) وما زال في السيرفر المزيد.
  void _maybeLoadMore() {
    if (!mounted || !_scroll.hasClients) {
      return;
    }
    final position = _scroll.position;
    if (position.extentAfter < 400) {
      context.read<NotificationsCubit>().loadMore();
    }
  }

  void _open(AppNotification item) {
    final cubit = context.read<NotificationsCubit>();
    if (!item.isRead) {
      cubit.markRead(item.id);
    }
    final taskId = item.taskId;
    final projectId = item.projectId;
    if (taskId != null) {
      widget.onOpenTask(taskId);
    } else if (projectId != null) {
      widget.onOpenProject(projectId);
    } else if (item.kind == NotificationKind.ticket) {
      widget.onOpenTicket(item.ticketId);
    }
  }

  Future<void> _markAll() async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<NotificationsCubit>();
    final failure = await cubit.markAllRead();
    if (!mounted) {
      return;
    }
    if (failure == null) {
      showMessage(context, l10n.notifAllMarkedRead);
    } else {
      showFailure(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final cubit = context.read<NotificationsCubit>();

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
            child: BlocConsumer<NotificationsCubit, NotificationsState>(
              listenWhen: (previous, current) {
                if (current is! NotificationsLoaded) {
                  return false;
                }
                final before =
                    previous is NotificationsLoaded ? previous.failureTick : 0;
                return current.failureTick > before;
              },
              listener: (context, state) {
                if (state is NotificationsLoaded &&
                    state.refreshFailure != null) {
                  showFailure(context, state.refreshFailure!);
                }
              },
              builder: (context, state) {
                final loaded = state is NotificationsLoaded ? state : null;

                // بعد كل بناء: إن كانت القائمة أقصر من الشاشة وفي السيرفر
                // المزيد نكمل التحميل.
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted &&
                      loaded != null &&
                      loaded.hasMore &&
                      _scroll.hasClients &&
                      _scroll.position.maxScrollExtent <= 0) {
                    cubit.loadMore();
                  }
                });

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screen,
                        AppSpacing.card,
                        AppSpacing.screen,
                        0,
                      ),
                      child: _Header(
                        title: l10n.notifications,
                        onBack: widget.onBack,
                        onMarkAll: loaded != null && loaded.hasUnread
                            ? _markAll
                            : null,
                        hasUnread: loaded?.hasUnread ?? false,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screen,
                      ),
                      child: NotificationFilterTabs(
                        selected: loaded?.filter ?? NotificationFilter.all,
                        onChanged: cubit.setFilter,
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
                    Expanded(
                      child: RefreshIndicator(
                        color: colors.primary,
                        backgroundColor: colors.surface,
                        onRefresh: () {
                          return state is NotificationsFailed
                              ? cubit.load()
                              : cubit.refresh();
                        },
                        child: _Body(
                          state: state,
                          controller: _scroll,
                          onRetry: cubit.load,
                          onOpen: _open,
                        ),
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
}

class _Body extends StatelessWidget {
  const _Body({
    required this.state,
    required this.controller,
    required this.onRetry,
    required this.onOpen,
  });

  final NotificationsState state;
  final ScrollController controller;
  final VoidCallback onRetry;
  final ValueChanged<AppNotification> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // كل الحالات داخل ListView قابل للتمرير حتى يعمل السحب للتحديث دائماً.
    return switch (state) {
      NotificationsLoading() => ListView(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [RowsSkeleton()],
        ),
      NotificationsFailed(:final failure) => ListView(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [ErrorRetryView(failure: failure, onRetry: onRetry)],
        ),
      NotificationsLoaded(:final visible, :final filter) when visible.isEmpty =>
        ListView(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            EmptyStateView(
              icon: Icons.notifications_off_outlined,
              message: switch (filter) {
                NotificationFilter.all => l10n.notifEmptyAll,
                NotificationFilter.unread => l10n.notifEmptyUnread,
                NotificationFilter.read => l10n.notifEmptyRead,
              },
            ),
          ],
        ),
      NotificationsLoaded(:final visible, :final isLoadingMore) =>
        ListView.separated(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            0,
            AppSpacing.screen,
            28,
          ),
          itemCount: visible.length + (isLoadingMore ? 1 : 0),
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index >= visible.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
              );
            }
            final item = visible[index];
            return NotificationTile(item: item, onTap: () => onOpen(item));
          },
        ),
    };
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.onBack,
    required this.onMarkAll,
    required this.hasUnread,
  });

  final String title;
  final VoidCallback onBack;

  /// null = لا غير مقروء، فالزر معطّل.
  final VoidCallback? onMarkAll;
  final bool hasUnread;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Row(
      children: [
        _CircleButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: onBack,
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: colors.primaryText,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primaryText,
                ),
          ),
        ),
        const SizedBox(width: 10),
        // يحلّ محلّ الجرس في التصميم: تعليم الكل كمقروء، والنقطة الحمراء
        // تعني وجود غير مقروء.
        _CircleButton(
          tooltip: l10n.notifMarkAllRead,
          onPressed: onMarkAll,
          child: Badge(
            isLabelVisible: hasUnread,
            smallSize: 10,
            backgroundColor: colors.danger,
            child: Icon(
              Icons.done_all_rounded,
              size: 24,
              color: onMarkAll == null
                  ? colors.secondaryText.withValues(alpha: 0.5)
                  : colors.primaryText,
            ),
          ),
        ),
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.tooltip,
    required this.onPressed,
    required this.child,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.surface,
        shape: CircleBorder(side: BorderSide(color: colors.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(width: 46, height: 46, child: Center(child: child)),
        ),
      ),
    );
  }
}
