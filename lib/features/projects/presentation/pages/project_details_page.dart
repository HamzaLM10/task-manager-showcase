import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../comments/domain/entities/comment.dart';
import '../../../comments/presentation/cubit/comments_cubit.dart';
import '../../../comments/presentation/widgets/comment_composer.dart';
import '../../../comments/presentation/widgets/comment_composer_controller.dart';
import '../../../comments/presentation/widgets/comments_section.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/action_buttons.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/project.dart';
import '../../domain/entities/project_task.dart';
import '../cubit/project_details_cubit.dart';
import '../cubit/project_details_state.dart';
import '../widgets/project_attachments_card.dart';
import '../widgets/project_header.dart';
import '../widgets/project_overview_cards.dart';
import '../widgets/project_progress_card.dart';
import '../widgets/project_stats_strip.dart';
import '../widgets/project_tab_bar.dart';
import '../widgets/project_tasks_card.dart';

/// تفاصيل مشروع: رأس بالحالة والزمن والفريق، وأربعة تبويبات (التفاصيل،
/// المهام، التعليقات، الوسائط). [initial] نسخة القائمة تُعرض فوراً ريثما
/// تصل بيانات السيرفر. التعديل والحذف يأتيان في الخطوة G3 والتعليقات بعدها.
class ProjectDetailsPage extends StatelessWidget {
  const ProjectDetailsPage({
    super.key,
    required this.projectId,
    required this.onEdit,
    this.onAddTask,
    this.onOpenTask,
    this.initial,
  });

  final int projectId;
  final Project? initial;

  /// يفتح نموذج التعديل ويعيد المشروع المحفوظ (أو null عند الإلغاء).
  final Future<Project?> Function(Project project) onEdit;

  /// يفتح نموذج مهمة جديدة داخل هذا المشروع (من الـ router). null = غير متاح.
  final void Function(Project project)? onAddTask;

  /// يفتح تفاصيل مهمة من تبويب المهام (من الـ router).
  final void Function(ProjectTask task)? onOpenTask;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>().state;
    final userId = auth is AuthAuthenticated ? auth.session.user.id : 0;

    return MultiBlocProvider(
      providers: [
        BlocProvider<ProjectDetailsCubit>(
          create: (_) => getIt<ProjectDetailsCubit>(
            param1: projectId,
            param2: initial,
          )..load(),
        ),
        // lazy (الافتراضي): لا تُجلب التعليقات إلا عند فتح تبويبها.
        BlocProvider<CommentsCubit>(
          create: (_) => getIt<CommentsCubit>(
            param1: CommentTarget.project(projectId),
            param2: userId,
          )..load(),
        ),
      ],
      child: _DetailsView(
        onEdit: onEdit,
        onAddTask: onAddTask,
        onOpenTask: onOpenTask,
      ),
    );
  }
}

class _DetailsView extends StatefulWidget {
  const _DetailsView({required this.onEdit, this.onAddTask, this.onOpenTask});

  final Future<Project?> Function(Project project) onEdit;
  final void Function(Project project)? onAddTask;
  final void Function(ProjectTask task)? onOpenTask;

  @override
  State<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends State<_DetailsView> {
  ProjectTab _tab = ProjectTab.details;
  final CommentComposerController _composer = CommentComposerController();

  @override
  void dispose() {
    _composer.dispose();
    super.dispose();
  }

  void _selectTab(ProjectTab tab) => setState(() => _tab = tab);

  Future<void> _edit(Project project) async {
    final cubit = context.read<ProjectDetailsCubit>();
    final saved = await widget.onEdit(project);
    if (saved != null) {
      await cubit.load();
    }
  }

  Future<void> _delete(Project project) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProjectDetailsCubit>();
    final confirmed = await confirmDialog(
      context,
      title: l10n.projectDeleteTitle,
      body: l10n.projectDeleteBody(project.name),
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
    showMessage(context, l10n.projectDeleted);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final bodyState = context.watch<ProjectDetailsCubit>().state;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final cubit = context.read<ProjectDetailsCubit>();

    final auth = context.watch<AuthBloc>().state;
    final canWrite = auth is AuthAuthenticated && auth.session.tenant.allowsWrites;
    final isLoaded = bodyState is ProjectDetailsLoaded;
    final showComposer =
        isLoaded && _tab == ProjectTab.comments && canWrite;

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
            child: BlocConsumer<ProjectDetailsCubit, ProjectDetailsState>(
              listenWhen: (previous, current) {
                if (current is! ProjectDetailsLoaded) {
                  return false;
                }
                final before =
                    previous is ProjectDetailsLoaded ? previous.failureTick : 0;
                return current.failureTick > before;
              },
              listener: (context, state) {
                if (state is ProjectDetailsLoaded &&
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
                    if (_tab == ProjectTab.comments && context.mounted) {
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
                          child: _TopBar(
                            title: AppLocalizations.of(context)!
                                .projectDetailsTitle,
                          ),
                        ),
                      ),
                      if (state is ProjectDetailsLoaded && state.isRefreshing)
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
                      ..._body(context, state, canWriteNow: canWrite),
                    ],
                  ),
                );
              },
            ),
          ),
          if (isLoaded && _tab != ProjectTab.comments)
            PositionedDirectional(
              end: AppSpacing.screen,
              bottom: 12,
              child: _FloatingActions(
                canWrite: canWrite,
                onManageTasks: () => _selectTab(ProjectTab.tasks),
                onEdit: () => _edit((bodyState as ProjectDetailsLoaded).project),
                onDelete: () =>
                    _delete((bodyState as ProjectDetailsLoaded).project),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    ProjectDetailsState state, {
    required bool canWriteNow,
  }) {
    final cubit = context.read<ProjectDetailsCubit>();
    final auth = context.read<AuthBloc>().state;
    // إضافة مهمة للمشروع: تحتاج الكتابة وميزة tasks ووجود الـ callback.
    final canAddTask = canWriteNow &&
        widget.onAddTask != null &&
        auth is AuthAuthenticated &&
        auth.session.tenant.hasFeature('tasks');
    // مساحة سفلية تتّسع للشريط العائم حتى لا يغطي آخر المحتوى.
    final padding = EdgeInsets.fromLTRB(
      AppSpacing.screen,
      AppSpacing.card,
      AppSpacing.screen,
      _tab == ProjectTab.comments ? AppSpacing.section : 104,
    );

    return switch (state) {
      ProjectDetailsLoading() => [
          SliverPadding(
            padding: padding,
            sliver: const SliverToBoxAdapter(child: _DetailsSkeleton()),
          ),
        ],
      ProjectDetailsFailed(:final failure) => [
          SliverToBoxAdapter(
            child: ErrorRetryView(failure: failure, onRetry: cubit.load),
          ),
        ],
      ProjectDetailsLoaded loaded => [
          SliverPadding(
            padding: padding,
            sliver: SliverToBoxAdapter(
              child: _Content(
                state: loaded,
                tab: _tab,
                onTabSelected: _selectTab,
                composer: _composer,
                canWrite: canWriteNow,
                onAddTask: canAddTask
                    ? () => widget.onAddTask!(loaded.project)
                    : null,
                onOpenTask: widget.onOpenTask,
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
    this.onAddTask,
    this.onOpenTask,
  });

  final VoidCallback? onAddTask;
  final void Function(ProjectTask task)? onOpenTask;
  final ProjectDetailsLoaded state;
  final ProjectTab tab;
  final ValueChanged<ProjectTab> onTabSelected;
  final CommentComposerController composer;
  final bool canWrite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProjectDetailsCubit>();
    final project = state.project;
    final description = project.description?.trim() ?? '';

    const gap = SizedBox(height: AppSpacing.card);

    final List<Widget> tabContent = switch (tab) {
      ProjectTab.details => [
          if (description.isNotEmpty) ...[
            ProjectDescriptionCard(description: description),
            gap,
          ],
          ProjectTeamCard(project: project),
          gap,
          ProjectStatsStrip(project: project),
          gap,
          ProjectProgressCard(
            tasks: state.tasks,
            failure: state.tasksFailure,
            onRetry: cubit.retryTasks,
            onViewDetails: () => onTabSelected(ProjectTab.tasks),
          ),
        ],
      ProjectTab.tasks => [
          if (onAddTask != null) ...[
            OutlinedActionButton(
              label: l10n.newTask,
              icon: Icons.add_rounded,
              onPressed: onAddTask!,
            ),
            gap,
          ],
          ProjectTasksCard(
            tasks: state.tasks,
            failure: state.tasksFailure,
            onRetry: cubit.retryTasks,
            onOpenTask: onOpenTask,
          ),
        ],
      ProjectTab.comments => [
          CommentsSection(composer: composer, canWrite: canWrite),
        ],
      ProjectTab.media => [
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
        ProjectHeader(project: project),
        const SizedBox(height: AppSpacing.section),
        ProjectTabBar(selected: tab, onSelected: onTabSelected),
        const SizedBox(height: AppSpacing.section),
        ...tabContent,
      ],
    );
  }
}

/// شريط إجراءات عائم صغير: "إدارة المهام" مميّز، وبجانبه تعديل وحذف
/// (يظهران فقط إن كانت الكتابة مسموحة). التعديل والحذف يعملان في G3.
class _FloatingActions extends StatelessWidget {
  const _FloatingActions({
    required this.canWrite,
    required this.onManageTasks,
    required this.onEdit,
    required this.onDelete,
  });

  final bool canWrite;
  final VoidCallback onManageTasks;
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
          Material(
            color: colors.primary,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: onManageTasks,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.checklist_rounded,
                      size: 20,
                      color: colors.onPrimary,
                    ),
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 76),
                      child: Text(
                        l10n.projectManageTasks,
                        maxLines: 2,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (canWrite) ...[
            const SizedBox(width: 4),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
