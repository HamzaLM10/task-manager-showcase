import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../comments/domain/entities/comment.dart';
import '../../../comments/presentation/cubit/comments_cubit.dart';
import '../../../comments/presentation/widgets/comment_composer.dart';
import '../../../comments/presentation/widgets/comment_composer_controller.dart';
import '../../../comments/presentation/widgets/comments_section.dart';
import '../../../projects/presentation/widgets/project_attachments_card.dart';
import '../../../projects/presentation/widgets/project_overview_cards.dart';
import '../../domain/entities/task.dart';
import '../cubit/task_details_cubit.dart';
import '../cubit/task_details_state.dart';
import '../widgets/task_assignees_card.dart';
import '../widgets/task_header.dart';
import '../widgets/task_stats_strip.dart';
import '../widgets/task_tab_bar.dart';

/// تفاصيل مهمة: رأس بالحالة والإنجاز والمسؤولين، وثلاثة تبويبات (التفاصيل،
/// التعليقات، الوسائط). [initial] نسخة القائمة تُعرض فوراً ريثما تصل بيانات
/// السيرفر. التعديل والحذف يظهران فقط إن كانت الكتابة مسموحة.
class TaskDetailsPage extends StatelessWidget {
  const TaskDetailsPage({
    super.key,
    required this.taskId,
    required this.onEdit,
    this.initial,
  });

  final int taskId;
  final Task? initial;

  /// يفتح نموذج التعديل ويعيد المهمة المحفوظة (أو null عند الإلغاء).
  final Future<Task?> Function(Task task) onEdit;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>().state;
    final userId = auth is AuthAuthenticated ? auth.session.user.id : 0;

    return MultiBlocProvider(
      providers: [
        BlocProvider<TaskDetailsCubit>(
          create: (_) => getIt<TaskDetailsCubit>(
            param1: taskId,
            param2: initial,
          )..load(),
        ),
        // نوع التعليقات للمهام `tasks`.
        BlocProvider<CommentsCubit>(
          create: (_) => getIt<CommentsCubit>(
            param1: CommentTarget.task(taskId),
            param2: userId,
          )..load(),
        ),
      ],
      child: _DetailsView(onEdit: onEdit),
    );
  }
}

class _DetailsView extends StatefulWidget {
  const _DetailsView({required this.onEdit});

  final Future<Task?> Function(Task task) onEdit;

  @override
  State<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends State<_DetailsView> {
  TaskTab _tab = TaskTab.details;
  final CommentComposerController _composer = CommentComposerController();

  @override
  void dispose() {
    _composer.dispose();
    super.dispose();
  }

  void _selectTab(TaskTab tab) => setState(() => _tab = tab);

  /// بعد الحفظ يعلن الـ repository DataChange.tasks فيُحدّث الـ cubit نفسه.
  Future<void> _edit(Task task) => widget.onEdit(task);

  Future<void> _delete(Task task) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<TaskDetailsCubit>();
    final confirmed = await confirmDialog(
      context,
      title: l10n.taskDeleteTitle,
      body: l10n.taskDeleteBody(task.title),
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
    showMessage(context, l10n.taskDeleted);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final bodyState = context.watch<TaskDetailsCubit>().state;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final cubit = context.read<TaskDetailsCubit>();

    final auth = context.watch<AuthBloc>().state;
    final canWrite =
        auth is AuthAuthenticated && auth.session.tenant.allowsWrites;
    final isLoaded = bodyState is TaskDetailsLoaded;
    final showComposer = isLoaded && _tab == TaskTab.comments && canWrite;

    return Scaffold(
      bottomNavigationBar:
          showComposer ? CommentComposer(controller: _composer) : null,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 260,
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
            child: BlocConsumer<TaskDetailsCubit, TaskDetailsState>(
              listenWhen: (previous, current) {
                if (current is! TaskDetailsLoaded) {
                  return false;
                }
                final before =
                    previous is TaskDetailsLoaded ? previous.failureTick : 0;
                return current.failureTick > before;
              },
              listener: (context, state) {
                if (state is TaskDetailsLoaded &&
                    state.refreshFailure != null) {
                  showFailure(context, state.refreshFailure!);
                }
              },
              builder: (context, state) {
                return RefreshIndicator(
                  color: colors.primary,
                  backgroundColor: colors.surface,
                  onRefresh: () async {
                    await cubit.load();
                    if (_tab == TaskTab.comments && context.mounted) {
                      await context.read<CommentsCubit>().refresh();
                    }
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
                          child: _TopBar(title: l10n.taskDetailsTitle),
                        ),
                      ),
                      if (state is TaskDetailsLoaded && state.isRefreshing)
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
                      ..._body(context, state),
                    ],
                  ),
                );
              },
            ),
          ),
          if (isLoaded && canWrite && _tab != TaskTab.comments)
            PositionedDirectional(
              end: AppSpacing.screen,
              bottom: 12,
              child: _FloatingActions(
                onEdit: () => _edit((bodyState as TaskDetailsLoaded).task),
                onDelete: () => _delete((bodyState as TaskDetailsLoaded).task),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _body(BuildContext context, TaskDetailsState state) {
    final cubit = context.read<TaskDetailsCubit>();
    final auth = context.read<AuthBloc>().state;
    final canWrite =
        auth is AuthAuthenticated && auth.session.tenant.allowsWrites;
    // مساحة سفلية تتّسع للشريط العائم حتى لا يغطي آخر المحتوى.
    final padding = EdgeInsets.fromLTRB(
      AppSpacing.screen,
      AppSpacing.card,
      AppSpacing.screen,
      _tab == TaskTab.comments ? AppSpacing.section : 104,
    );

    return switch (state) {
      TaskDetailsLoading() => [
          SliverPadding(
            padding: padding,
            sliver: const SliverToBoxAdapter(child: _DetailsSkeleton()),
          ),
        ],
      TaskDetailsFailed(:final failure) => [
          SliverToBoxAdapter(
            child: ErrorRetryView(failure: failure, onRetry: cubit.load),
          ),
        ],
      TaskDetailsLoaded loaded => [
          SliverPadding(
            padding: padding,
            sliver: SliverToBoxAdapter(
              child: _Content(
                state: loaded,
                tab: _tab,
                onTabSelected: _selectTab,
                composer: _composer,
                canWrite: canWrite,
              ),
            ),
          ),
        ],
    };
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Tooltip(
          message: MaterialLocalizations.of(context).backButtonTooltip,
          child: Material(
            color: colors.surface,
            shape: CircleBorder(side: BorderSide(color: colors.border)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => context.pop(),
              child: SizedBox(
                width: 46,
                height: 46,
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: colors.primaryText,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            title,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.primaryText,
            ),
          ),
        ),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.state,
    required this.tab,
    required this.onTabSelected,
    required this.composer,
    required this.canWrite,
  });

  final TaskDetailsLoaded state;
  final TaskTab tab;
  final ValueChanged<TaskTab> onTabSelected;
  final CommentComposerController composer;
  final bool canWrite;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TaskDetailsCubit>();
    final task = state.task;
    final description = task.description?.trim() ?? '';

    const gap = SizedBox(height: AppSpacing.card);

    final List<Widget> tabContent = switch (tab) {
      TaskTab.details => [
          if (description.isNotEmpty) ...[
            ProjectDescriptionCard(description: description),
            gap,
          ],
          TaskAssigneesCard(task: task),
          gap,
          TaskStatsStrip(task: task),
        ],
      TaskTab.comments => [
          CommentsSection(composer: composer, canWrite: canWrite),
        ],
      TaskTab.media => [
          ProjectAttachmentsCard(
            attachments: state.attachments,
            failure: state.attachmentsFailure,
            onRetry: cubit.retryAttachments,
          ),
        ],
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TaskHeader(task: task),
        const SizedBox(height: AppSpacing.section),
        TaskTabBar(selected: tab, onSelected: onTabSelected),
        const SizedBox(height: AppSpacing.section),
        ...tabContent,
      ],
    );
  }
}

/// شريط إجراءات عائم صغير: تعديل وحذف (يظهر فقط إن كانت الكتابة مسموحة).
class _FloatingActions extends StatelessWidget {
  const _FloatingActions({required this.onEdit, required this.onDelete});

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MiniAction(
            icon: Icons.edit_outlined,
            label: l10n.edit,
            color: colors.primaryText,
            onTap: onEdit,
          ),
          _MiniAction(
            icon: Icons.delete_outline_rounded,
            label: l10n.delete,
            color: colors.danger,
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// هيكل تحميل عند فتح التفاصيل بلا نسخة من القائمة.
class _DetailsSkeleton extends StatelessWidget {
  const _DetailsSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    Widget card(Widget child) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.card + 2),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card + 4),
          border: Border.all(color: colors.border),
        ),
        child: child,
      );
    }

    return SkeletonPulse(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(width: 200, height: 24),
          const SizedBox(height: 12),
          const Row(
            children: [
              SkeletonBox(width: 90, height: 22, radius: 11),
              SizedBox(width: 8),
              SkeletonBox(width: 70, height: 22, radius: 11),
            ],
          ),
          const SizedBox(height: AppSpacing.section),
          card(
            const Row(
              children: [
                SkeletonBox(width: 88, height: 88, circle: true),
                SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 120, height: 14),
                      SizedBox(height: 14),
                      SkeletonBox(width: 120, height: 14),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.card),
          card(
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 90, height: 16),
                SizedBox(height: 14),
                SkeletonBox(height: 12),
                SizedBox(height: 8),
                SkeletonBox(width: 220, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
