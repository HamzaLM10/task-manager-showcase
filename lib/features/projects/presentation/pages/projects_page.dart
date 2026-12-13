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
import '../../domain/entities/project.dart';
import '../../domain/entities/project_enums.dart';
import '../../domain/entities/project_filter.dart';
import '../cubit/projects_cubit.dart';
import '../cubit/projects_state.dart';
import '../widgets/project_card.dart';
import '../widgets/project_status_chips.dart';
import '../widgets/projects_filter_sheet.dart';
import '../widgets/projects_overview_row.dart';
import '../widgets/projects_skeleton.dart';

/// تبويب المشاريع: قائمة بطاقات مع بحث وفلتر وأرقام ملخّصة، من الكاش أولاً
/// ثم السيرفر. الإنشاء والتعديل والحذف تأتي في خطوات لاحقة.
/// [onOpenProject] يفتح صفحة التفاصيل (التنقل يأتي من الـ router).
class ProjectsPage extends StatelessWidget {
  const ProjectsPage({
    super.key,
    required this.onOpenProject,
    required this.onNewProject,
    required this.onOpenNotifications,
    this.statusRequest,
    this.requestNonce,
  });

  final ValueChanged<Project> onOpenProject;
  final VoidCallback onNewProject;

  /// يفتح صفحة الإشعارات (التنقل من الـ router).
  final VoidCallback onOpenNotifications;

  /// حالة مطلوبة من الداشبورد: مفتاح API، أو "all" للكل، أو null بلا طلب.
  /// [requestNonce] يتغيّر مع كل تنقّل حتى يُطبَّق الفلتر ولو تكرر المفتاح.
  final String? statusRequest;
  final String? requestNonce;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    final tenant = auth.session.tenant;

    // ميزة projects غير مفعلة للشركة: لا نستدعي الـ API أصلاً.
    if (!tenant.hasFeature('projects')) {
      return const _UnavailableView();
    }

    return BlocProvider<ProjectsCubit>(
      create: (_) => getIt<ProjectsCubit>()..load(),
      // الكتابة (إنشاء/تعديل/حذف) تختفي إذا كانت الشركة لا تسمح بها.
      child: _ProjectsView(
        canManage: tenant.allowsWrites,
        onOpenProject: onOpenProject,
        onNewProject: onNewProject,
        onOpenNotifications: onOpenNotifications,
        statusRequest: statusRequest,
        requestNonce: requestNonce,
      ),
    );
  }
}

class _ProjectsView extends StatefulWidget {
  const _ProjectsView({
    required this.canManage,
    required this.onOpenProject,
    required this.onNewProject,
    required this.onOpenNotifications,
    required this.statusRequest,
    required this.requestNonce,
  });

  final bool canManage;
  final ValueChanged<Project> onOpenProject;
  final VoidCallback onNewProject;
  final VoidCallback onOpenNotifications;
  final String? statusRequest;
  final String? requestNonce;

  @override
  State<_ProjectsView> createState() => _ProjectsViewState();
}

class _ProjectsViewState extends State<_ProjectsView> {
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyStatusRequest());
  }

  @override
  void didUpdateWidget(covariant _ProjectsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.requestNonce != widget.requestNonce) {
      _applyStatusRequest();
    }
  }

  /// يطبّق حالة الداشبورد على الفلتر (all = بلا حالة).
  void _applyStatusRequest() {
    final key = widget.statusRequest;
    if (!mounted || key == null) {
      return;
    }
    ProjectStatus? status;
    for (final candidate in ProjectStatus.values) {
      if (candidate.apiValue == key) {
        status = candidate;
      }
    }
    context.read<ProjectsCubit>().setStatus(status);
  }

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
        context.read<ProjectsCubit>().setQuery(value);
      }
    });
  }

  Future<void> _openFilter() async {
    final cubit = context.read<ProjectsCubit>();
    final result = await showProjectFilterSheet(
      context,
      current: cubit.filter,
    );
    if (result != null && mounted) {
      await cubit.setFilter(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final cubit = context.read<ProjectsCubit>();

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
            child: BlocConsumer<ProjectsCubit, ProjectsState>(
              listenWhen: (previous, current) {
                if (current is! ProjectsLoaded) {
                  return false;
                }
                final before =
                    previous is ProjectsLoaded ? previous.failureTick : 0;
                return current.failureTick > before;
              },
              listener: (context, state) {
                if (state is ProjectsLoaded && state.refreshFailure != null) {
                  showFailure(context, state.refreshFailure!);
                }
              },
              builder: (context, state) {
                return RefreshIndicator(
                  color: colors.primary,
                  backgroundColor: colors.surface,
                  onRefresh: () {
                    return state is ProjectsFailed
                        ? cubit.load()
                        : cubit.refresh();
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
                            onNewProject: widget.onNewProject,
                            onBell: widget.onOpenNotifications,
                            filter: cubit.filter,
                            onStatus: cubit.setStatus,
                            overview:
                                state is ProjectsLoaded ? state.overview : null,
                          ),
                        ),
                      ),
                      if (state is ProjectsLoaded && state.isRefreshing)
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
    ProjectsState state,
    AppLocalizations l10n,
  ) {
    final cubit = context.read<ProjectsCubit>();
    const padding = EdgeInsets.fromLTRB(
      AppSpacing.screen,
      AppSpacing.card,
      AppSpacing.screen,
      AppSpacing.section + 8,
    );

    return switch (state) {
      ProjectsLoading() => const [
          SliverPadding(
            padding: padding,
            sliver: SliverToBoxAdapter(child: ProjectsSkeleton()),
          ),
        ],
      ProjectsFailed(:final failure) => [
          SliverToBoxAdapter(
            child: ErrorRetryView(failure: failure, onRetry: cubit.load),
          ),
        ],
      ProjectsLoaded(:final items) when items.isEmpty => [
          SliverToBoxAdapter(
            child: EmptyStateView(
              icon: Icons.folder_open_rounded,
              message: cubit.filter.isEmpty && cubit.query.isEmpty
                  ? l10n.projectsEmpty
                  : l10n.projectsNoResults,
            ),
          ),
        ],
      ProjectsLoaded(:final items) => [
          SliverPadding(
            padding: padding,
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final project = items[index];
                return ProjectCard(
                  key: ValueKey(project.id),
                  project: project,
                  onTap: () => widget.onOpenProject(project),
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
    required this.onNewProject,
    required this.onBell,
    required this.filter,
    required this.onStatus,
    required this.overview,
  });

  final bool canManage;
  final TextEditingController controller;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onFilter;
  final VoidCallback onNewProject;
  final VoidCallback onBell;
  final ProjectFilter filter;
  final ValueChanged<ProjectStatus?> onStatus;
  final ProjectsOverview? overview;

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
                    l10n.projectsTitle,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.projectsSubtitle,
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
            label: l10n.newProject,
            icon: Icons.add_rounded,
            onPressed: onNewProject,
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
          ProjectsOverviewRow(overview: overview!),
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
              hintText: l10n.searchProjectsHint,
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
          message: l10n.filterProjectsTitle,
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
