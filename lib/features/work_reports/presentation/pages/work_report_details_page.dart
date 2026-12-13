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
import '../../domain/entities/work_report.dart';
import '../cubit/work_report_details_cubit.dart';
import '../cubit/work_report_details_state.dart';
import '../widgets/work_report_context_card.dart';
import '../widgets/work_report_header.dart';
import '../widgets/work_report_tab_bar.dart';

/// تفاصيل تقرير: رأس بالكاتب والتاريخ، وتبويبان: التفاصيل (الملخص ثم
/// المشاريع والمهام كلٌّ على حدة مع ما كُتب عن كل منها، والمرفقات) والتعليقات.
/// [initial] نسخة القائمة تُعرض فوراً ريثما تصل بيانات السيرفر.
class WorkReportDetailsPage extends StatelessWidget {
  const WorkReportDetailsPage({
    super.key,
    required this.reportId,
    required this.onOpenProject,
    required this.onOpenTask,
    this.initial,
  });

  final int reportId;
  final WorkReport? initial;

  /// يفتحان المشروع أو المهمة المذكورة في التقرير (التنقل من الـ router).
  final ValueChanged<int> onOpenProject;
  final ValueChanged<int> onOpenTask;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>().state;
    final userId = auth is AuthAuthenticated ? auth.session.user.id : 0;

    return MultiBlocProvider(
      providers: [
        BlocProvider<WorkReportDetailsCubit>(
          create: (_) => getIt<WorkReportDetailsCubit>(
            param1: reportId,
            param2: initial,
          )..load(),
        ),
        BlocProvider<CommentsCubit>(
          create: (_) => getIt<CommentsCubit>(
            param1: CommentTarget.workReport(reportId),
            param2: userId,
          )..load(),
        ),
      ],
      child: _DetailsView(
        onOpenProject: onOpenProject,
        onOpenTask: onOpenTask,
      ),
    );
  }
}

class _DetailsView extends StatefulWidget {
  const _DetailsView({required this.onOpenProject, required this.onOpenTask});

  final ValueChanged<int> onOpenProject;
  final ValueChanged<int> onOpenTask;

  @override
  State<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends State<_DetailsView> {
  ReportTab _tab = ReportTab.details;
  final CommentComposerController _composer = CommentComposerController();

  @override
  void dispose() {
    _composer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final bodyState = context.watch<WorkReportDetailsCubit>().state;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final cubit = context.read<WorkReportDetailsCubit>();

    final auth = context.watch<AuthBloc>().state;
    final canWrite =
        auth is AuthAuthenticated && auth.session.tenant.allowsWrites;
    final showComposer = bodyState is WorkReportDetailsLoaded &&
        _tab == ReportTab.comments &&
        canWrite;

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
            child: BlocConsumer<WorkReportDetailsCubit, WorkReportDetailsState>(
              listenWhen: (previous, current) {
                if (current is! WorkReportDetailsLoaded) {
                  return false;
                }
                final before = previous is WorkReportDetailsLoaded
                    ? previous.failureTick
                    : 0;
                return current.failureTick > before;
              },
              listener: (context, state) {
                if (state is WorkReportDetailsLoaded &&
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
                    if (_tab == ReportTab.comments && context.mounted) {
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
                          child: _TopBar(title: l10n.reportDetailsTitle),
                        ),
                      ),
                      if (state is WorkReportDetailsLoaded &&
                          state.isRefreshing)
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
                      ..._body(context, state, canWrite),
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
    WorkReportDetailsState state,
    bool canWrite,
  ) {
    final cubit = context.read<WorkReportDetailsCubit>();
    final padding = EdgeInsets.fromLTRB(
      AppSpacing.screen,
      AppSpacing.card,
      AppSpacing.screen,
      AppSpacing.section + 8,
    );

    return switch (state) {
      WorkReportDetailsLoading() => [
          SliverPadding(
            padding: padding,
            sliver: const SliverToBoxAdapter(child: _DetailsSkeleton()),
          ),
        ],
      WorkReportDetailsFailed(:final failure) => [
          SliverToBoxAdapter(
            child: ErrorRetryView(failure: failure, onRetry: cubit.load),
          ),
        ],
      WorkReportDetailsLoaded loaded => [
          SliverPadding(
            padding: padding,
            sliver: SliverToBoxAdapter(
              child: _Content(
                report: loaded.report,
                tab: _tab,
                onTabSelected: (tab) => setState(() => _tab = tab),
                composer: _composer,
                canWrite: canWrite,
                onOpenProject: widget.onOpenProject,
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
    required this.report,
    required this.tab,
    required this.onTabSelected,
    required this.composer,
    required this.canWrite,
    required this.onOpenProject,
    required this.onOpenTask,
  });

  final WorkReport report;
  final ReportTab tab;
  final ValueChanged<ReportTab> onTabSelected;
  final CommentComposerController composer;
  final bool canWrite;
  final ValueChanged<int> onOpenProject;
  final ValueChanged<int> onOpenTask;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final description = report.description?.trim() ?? '';
    const gap = SizedBox(height: AppSpacing.card);

    final List<Widget> tabContent = switch (tab) {
      ReportTab.details => [
          if (description.isNotEmpty) ...[
            ProjectDescriptionCard(description: description),
            gap,
          ],
          if (report.isGeneral) ...[
            _GeneralNotice(),
            gap,
          ],
          if (report.projects.isNotEmpty) ...[
            WorkReportContextCard(
              title: l10n.reportProjectsTitle,
              icon: Icons.folder_rounded,
              color: colors.accent,
              items: report.projects,
              onOpen: (item) => onOpenProject(item.id),
            ),
            gap,
          ],
          if (report.tasks.isNotEmpty) ...[
            WorkReportContextCard(
              title: l10n.reportTasksTitle,
              icon: Icons.check_circle_outline_rounded,
              color: colors.info,
              items: report.tasks,
              onOpen: (item) => onOpenTask(item.id),
            ),
            gap,
          ],
          if (report.attachments.isNotEmpty)
            ProjectAttachmentsCard(
              attachments: report.attachments,
              failure: null,
              onRetry: () {},
            ),
        ],
      ReportTab.comments => [
          CommentsSection(composer: composer, canWrite: canWrite),
        ],
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WorkReportHeader(report: report),
        const SizedBox(height: AppSpacing.section),
        WorkReportTabBar(selected: tab, onSelected: onTabSelected),
        const SizedBox(height: AppSpacing.section),
        ...tabContent,
      ],
    );
  }
}

class _GeneralNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.card + 2),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Icon(Icons.public_rounded, color: colors.secondaryText),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.reportGeneralHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.secondaryText,
                    height: 1.5,
                  ),
            ),
          ),
        ],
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

    return SkeletonPulse(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              SkeletonBox(width: 64, height: 64, circle: true),
              SizedBox(width: 14),
              Expanded(child: SkeletonBox(height: 40)),
            ],
          ),
          const SizedBox(height: 16),
          const SkeletonBox(width: 200, height: 14),
          const SizedBox(height: AppSpacing.section),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.card + 2),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppRadius.card + 4),
              border: Border.all(color: colors.border),
            ),
            child: const Column(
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
