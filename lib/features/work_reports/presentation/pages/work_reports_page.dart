import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/notification_bell_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../members/presentation/cubit/items_state.dart';
import '../../../projects/presentation/widgets/projects_skeleton.dart';
import '../../domain/entities/work_report.dart';
import '../cubit/work_reports_cubit.dart';
import '../widgets/work_report_card.dart';
import '../widgets/work_report_period_chips.dart';
import '../widgets/work_report_visuals.dart';

/// تقارير الموظفين: بحث من السيرفر وفلتر فترة محلي، من الكاش أولاً ثم
/// السيرفر. التنقل يأتي من الـ router عبر callbacks.
class WorkReportsPage extends StatelessWidget {
  const WorkReportsPage({
    super.key,
    required this.onOpen,
    required this.onOpenNotifications,
  });

  final ValueChanged<WorkReport> onOpen;
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }

    // ميزة work_reports غير مفعلة للشركة: لا نستدعي الـ API أصلاً.
    if (!auth.session.tenant.hasFeature('work_reports')) {
      return const _UnavailableView();
    }

    return BlocProvider<WorkReportsCubit>(
      create: (_) => getIt<WorkReportsCubit>()..load(),
      child: _View(onOpen: onOpen, onOpenNotifications: onOpenNotifications),
    );
  }
}

class _View extends StatefulWidget {
  const _View({required this.onOpen, required this.onOpenNotifications});

  final ValueChanged<WorkReport> onOpen;
  final VoidCallback onOpenNotifications;

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;
  ReportPeriod _period = ReportPeriod.all;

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
        context.read<WorkReportsCubit>().setQuery(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final cubit = context.read<WorkReportsCubit>();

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
            child: BlocConsumer<WorkReportsCubit, ItemsState<WorkReport>>(
              listenWhen: (previous, current) {
                if (current is! ItemsLoaded<WorkReport>) {
                  return false;
                }
                final before =
                    previous is ItemsLoaded<WorkReport> ? previous.failureTick : 0;
                return current.failureTick > before;
              },
              listener: (context, state) {
                if (state is ItemsLoaded<WorkReport> &&
                    state.refreshFailure != null) {
                  showFailure(context, state.refreshFailure!);
                }
              },
              builder: (context, state) {
                return RefreshIndicator(
                  color: colors.primary,
                  backgroundColor: colors.surface,
                  onRefresh: () {
                    return state is ItemsFailed<WorkReport>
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
                            controller: _search,
                            onSearchChanged: _onSearchChanged,
                            onBell: widget.onOpenNotifications,
                            period: _period,
                            onPeriod: (value) => setState(() => _period = value),
                          ),
                        ),
                      ),
                      if (state is ItemsLoaded<WorkReport> &&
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
    ItemsState<WorkReport> state,
    AppLocalizations l10n,
  ) {
    final cubit = context.read<WorkReportsCubit>();
    const padding = EdgeInsets.fromLTRB(
      AppSpacing.screen,
      AppSpacing.card,
      AppSpacing.screen,
      AppSpacing.section + 8,
    );

    return switch (state) {
      ItemsLoading<WorkReport>() => const [
          SliverPadding(
            padding: padding,
            sliver: SliverToBoxAdapter(child: ProjectsSkeleton()),
          ),
        ],
      ItemsFailed<WorkReport>(:final failure) => [
          SliverToBoxAdapter(
            child: ErrorRetryView(failure: failure, onRetry: cubit.load),
          ),
        ],
      ItemsLoaded<WorkReport>(:final items) => _list(context, items, l10n),
    };
  }

  List<Widget> _list(
    BuildContext context,
    List<WorkReport> all,
    AppLocalizations l10n,
  ) {
    final cubit = context.read<WorkReportsCubit>();
    final now = DateTime.now();
    final firstDay = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final items = [
      for (final report in all)
        if (_period.matches(report.createdAt, now, firstDay)) report,
    ];

    if (items.isEmpty) {
      final filtered = cubit.query.isNotEmpty || _period != ReportPeriod.all;
      return [
        SliverToBoxAdapter(
          child: EmptyStateView(
            icon: Icons.description_outlined,
            message: filtered ? l10n.reportsNoResults : l10n.reportsEmpty,
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.card,
          AppSpacing.screen,
          0,
        ),
        sliver: SliverToBoxAdapter(
          child: Text(
            l10n.reportsTotal(items.length),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: context.colors.secondaryText,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          12,
          AppSpacing.screen,
          AppSpacing.section + 8,
        ),
        sliver: SliverList.separated(
          itemCount: items.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final report = items[index];
            return WorkReportCard(
              key: ValueKey(report.id),
              report: report,
              onTap: () => widget.onOpen(report),
            );
          },
        ),
      ),
    ];
  }
}

class _Top extends StatelessWidget {
  const _Top({
    required this.controller,
    required this.onSearchChanged,
    required this.onBell,
    required this.period,
    required this.onPeriod,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onBell;
  final ReportPeriod period;
  final ValueChanged<ReportPeriod> onPeriod;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppRadius.input);

    OutlineInputBorder border(Color color) {
      return OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.workReportsTitle,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.reportsSubtitle,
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
        const SizedBox(height: 18),
        TextField(
          controller: controller,
          onChanged: onSearchChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.searchReportsHint,
            prefixIcon: Icon(Icons.search_rounded, color: colors.secondaryText),
            filled: true,
            fillColor: colors.inputBackground,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            enabledBorder: border(colors.inputBorder),
            focusedBorder: border(colors.accent),
            border: border(colors.inputBorder),
          ),
        ),
        const SizedBox(height: 14),
        WorkReportPeriodChips(selected: period, onSelected: onPeriod),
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
