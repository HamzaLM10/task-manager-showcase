import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/action_buttons.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/notification_bell_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../projects/domain/entities/project_enums.dart';
import '../../../projects/domain/entities/project_filter.dart';
import '../../../projects/presentation/widgets/project_status_chips.dart';
import '../../../projects/presentation/widgets/projects_filter_sheet.dart';
import '../../../projects/presentation/widgets/projects_skeleton.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_filter.dart';
import '../cubit/tasks_cubit.dart';
import '../cubit/tasks_state.dart';
import '../widgets/task_card.dart';
import '../widgets/tasks_overview_row.dart';

/// تبويب المهام: المهام المستقلة فقط (التي ليس لها مشروع)، مع بحث وفلتر
/// وأرقام ملخّصة، من الكاش أولاً ثم السيرفر. مهام كل مشروع تُعرض داخل
/// تفاصيل مشروعها. التنقل يأتي من الـ router عبر callbacks.
class TasksPage extends StatelessWidget {
  const TasksPage({
    super.key,
    required this.onOpenTask,
    required this.onNewTask,
    required this.onOpenNotifications,
  });

  final ValueChanged<Task> onOpenTask;
  final VoidCallback onNewTask;

  /// يفتح صفحة الإشعارات (التنقل من الـ router).
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    final tenant = auth.session.tenant;

    // ميزة tasks غير مفعلة للشركة: لا نستدعي الـ API أصلاً.
    if (!tenant.hasFeature('tasks')) {
      return const _UnavailableView();
    }

    return BlocProvider<TasksCubit>(
      create: (_) => getIt<TasksCubit>()..load(),
      // الكتابة (إنشاء/تعديل/حذف) تختفي إذا كانت الشركة لا تسمح بها.
      child: _TasksView(
        canManage: tenant.allowsWrites,
        onOpenTask: onOpenTask,
        onNewTask: onNewTask,
        onOpenNotifications: onOpenNotifications,
      ),
    );
  }
}

class _TasksView extends StatefulWidget {
  const _TasksView({
    required this.canManage,
    required this.onOpenTask,
    required this.onNewTask,
    required this.onOpenNotifications,
  });

  final bool canManage;
  final ValueChanged<Task> onOpenTask;
  final VoidCallback onNewTask;
  final VoidCallback onOpenNotifications;

  @override
  State<_TasksView> createState() => _TasksViewState();
}

class _TasksViewState extends State<_TasksView> {
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    // انتظار قصير حتى لا نرسل طلباً مع كل حرف.
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        context.read<TasksCubit>().setQuery(value);
      }
    });
  }

  /// نعيد استعمال ورقة تصفية المشاريع (أولوية + تاريخ) بتحويل الفلتر.
  Future<void> _openFilter() async {
    final cubit = context.read<TasksCubit>();
    final current = cubit.filter;
    final result = await showProjectFilterSheet(
      context,
      current: ProjectFilter(
        priority: current.priority,
        startFrom: current.startFrom,
        endTo: current.endTo,
      ),
      title: AppLocalizations.of(context)!.filterTasksTitle,
    );
    if (result != null && mounted) {
      await cubit.setFilter(
        current.withAdvanced(
          priority: result.priority,
          startFrom: result.startFrom,
          endTo: result.endTo,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final cubit = context.read<TasksCubit>();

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
            child: BlocConsumer<TasksCubit, TasksState>(
              listenWhen: (previous, current) {
                if (current is! TasksLoaded) {
                  return false;
                }
                final before = previous is TasksLoaded ? previous.failureTick : 0;
                return current.failureTick > before;
              },
              listener: (context, state) {
                if (state is TasksLoaded && state.refreshFailure != null) {
                  showFailure(context, state.refreshFailure!);
                }
              },
              builder: (context, state) {
                return RefreshIndicator(
                  color: colors.primary,
                  backgroundColor: colors.surface,
                  onRefresh: () {
                    return state is TasksFailed ? cubit.load() : cubit.refresh();
                  },
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screen,
                          AppSpacing.card,
                          AppSpacing.screen,
                          0,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: _Top(
                            canManage: widget.canManage,
                            controller: _search,
                            onSearchChanged: _onSearchChanged,
                            onFilter: _openFilter,
                            onNewTask: widget.onNewTask,
                            onBell: widget.onOpenNotifications,
                            filter: cubit.filter,
                            onStatus: cubit.setStatus,
                            overview: state is TasksLoaded ? state.overview : null,
                          ),
                        ),
                      ),
                      if (state is TasksLoaded && state.isRefreshing)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              color: colors.accent,
                              backgroundColor: colors.surface,
                            ),
                          ),
                        ),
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
    TasksState state,
    AppLocalizations l10n,
  ) {
    final cubit = context.read<TasksCubit>();
    const padding = EdgeInsets.fromLTRB(
      AppSpacing.screen,
      AppSpacing.card,
      AppSpacing.screen,
      AppSpacing.section + 8,
    );

    return switch (state) {
      TasksLoading() => const [
          SliverPadding(
            padding: padding,
            sliver: SliverToBoxAdapter(child: ProjectsSkeleton()),
          ),
        ],
      TasksFailed(:final failure) => [
          SliverToBoxAdapter(
            child: ErrorRetryView(failure: failure, onRetry: cubit.load),
          ),
        ],
      TasksLoaded(:final items) when items.isEmpty => [
          SliverToBoxAdapter(
            child: EmptyStateView(
              icon: Icons.task_alt_rounded,
              message: cubit.filter.isEmpty && cubit.query.isEmpty
                  ? l10n.tasksEmpty
                  : l10n.tasksNoResults,
            ),
          ),
        ],
      TasksLoaded(:final items) => [
          SliverPadding(
            padding: padding,
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final task = items[index];
                return TaskCard(
                  key: ValueKey(task.id),
                  task: task,
                  onTap: () => widget.onOpenTask(task),
                );
              },
            ),
          ),
        ],
    };
  }
}

class _Top extends StatelessWidget {
  const _Top({
    required this.canManage,
    required this.controller,
    required this.onSearchChanged,
    required this.onFilter,
    required this.onNewTask,
    required this.onBell,
    required this.filter,
    required this.onStatus,
    required this.overview,
  });

  final bool canManage;
  final TextEditingController controller;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onFilter;
  final VoidCallback onNewTask;
  final VoidCallback onBell;
  final TaskFilter filter;
  final ValueChanged<ProjectStatus?> onStatus;
  final TasksOverview? overview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.tasksTitle,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.tasksSubtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            NotificationBellButton(onPressed: onBell),
          ],
        ),
        if (canManage) ...[
          const SizedBox(height: 18),
          GradientActionButton(
            label: l10n.newTask,
            icon: Icons.add_rounded,
            onPressed: onNewTask,
          ),
        ],
        const SizedBox(height: 16),
        _SearchRow(
          controller: controller,
          onChanged: onSearchChanged,
          onFilter: onFilter,
          filterActive: filter.hasAdvanced,
        ),
        const SizedBox(height: 14),
        ProjectStatusChips(selected: filter.status, onSelected: onStatus),
        if (overview != null) ...[
          const SizedBox(height: 16),
          TasksOverviewRow(overview: overview!),
        ],
      ],
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.controller,
    required this.onChanged,
    required this.onFilter,
    required this.filterActive,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilter;
  final bool filterActive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.input);

    OutlineInputBorder border(Color color) {
      return OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color),
      );
    }

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.searchTasksHint,
              prefixIcon:
                  Icon(Icons.search_rounded, color: colors.secondaryText),
              filled: true,
              fillColor: colors.inputBackground,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              enabledBorder: border(colors.inputBorder),
              focusedBorder: border(colors.accent),
              border: border(colors.inputBorder),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Tooltip(
          message: l10n.filterTasksTitle,
          child: Material(
            color: colors.inputBackground,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(
                color: filterActive ? colors.accent : colors.inputBorder,
              ),
            ),
            child: InkWell(
              customBorder: RoundedRectangleBorder(borderRadius: radius),
              onTap: onFilter,
              child: SizedBox(
                width: 50,
                height: 50,
                child: Badge(
                  isLabelVisible: filterActive,
                  smallSize: 9,
                  backgroundColor: colors.accent,
                  child: Icon(
                    Icons.filter_list_rounded,
                    color: colors.primaryText,
                  ),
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
