import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/action_buttons.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/audit_log.dart';
import '../cubit/audit_logs_cubit.dart';
import '../widgets/audit_log_card.dart';
import '../widgets/audit_log_details_sheet.dart';
import '../widgets/audit_visuals.dart';

class AuditLogsPage extends StatelessWidget {
  const AuditLogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuditLogsCubit>(
      create: (_) => getIt<AuditLogsCubit>()..load(),
      child: const _AuditLogsView(),
    );
  }
}

class _AuditLogsView extends StatefulWidget {
  const _AuditLogsView();

  @override
  State<_AuditLogsView> createState() => _AuditLogsViewState();
}

class _AuditLogsViewState extends State<_AuditLogsView> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.hasClients &&
        _scroll.position.pixels >= _scroll.position.maxScrollExtent - 300) {
      context.read<AuditLogsCubit>().loadMore();
    }
  }

  Future<void> _openFilter() async {
    final cubit = context.read<AuditLogsCubit>();
    final result = await showModalBottomSheet<AuditLogFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _FilterSheet(initial: cubit.filter),
    );
    if (result != null) {
      await cubit.applyFilter(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final cubit = context.read<AuditLogsCubit>();
    final filterActive = context.watch<AuditLogsCubit>().filter.isActive;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 200,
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.auditLogsTitle,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.primaryText,
                              ),
                            ),
                            Text(
                              l10n.auditLogsSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Material(
                        color: filterActive ? colors.primary : colors.surface,
                        shape: CircleBorder(
                          side: BorderSide(color: colors.border),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _openFilter,
                          child: SizedBox(
                            width: 46,
                            height: 46,
                            child: Icon(
                              Icons.tune_rounded,
                              color: filterActive
                                  ? colors.onPrimary
                                  : colors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: BlocConsumer<AuditLogsCubit, AuditLogsState>(
                    listenWhen: (previous, current) =>
                        current is AuditLogsLoaded &&
                        current.refreshFailure != null &&
                        (previous is! AuditLogsLoaded ||
                            previous.failureTick != current.failureTick),
                    listener: (context, state) {
                      if (state is AuditLogsLoaded &&
                          state.refreshFailure != null) {
                        showFailure(context, state.refreshFailure!);
                      }
                    },
                    builder: (context, state) {
                      return switch (state) {
                        AuditLogsLoading() =>
                          const SingleChildScrollView(child: RowsSkeleton()),
                        AuditLogsFailed(:final failure) => SingleChildScrollView(
                            child: ErrorRetryView(
                              failure: failure,
                              onRetry: cubit.load,
                            ),
                          ),
                        final AuditLogsLoaded loaded => _list(loaded, cubit),
                      };
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(AuditLogsLoaded state, AuditLogsCubit cubit) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        if (state.isRefreshing) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: RefreshIndicator(
            onRefresh: cubit.refresh,
            child: state.logs.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 60),
                      EmptyStateView(
                        icon: Icons.history_rounded,
                        message: l10n.auditLogsEmpty,
                      ),
                    ],
                  )
                : ListView.separated(
                    controller: _scroll,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      4,
                      AppSpacing.screen,
                      32,
                    ),
                    itemCount: state.logs.length + (state.hasMore ? 1 : 0),
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index >= state.logs.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2.5),
                            ),
                          ),
                        );
                      }
                      final log = state.logs[index];
                      return AuditLogCard(
                        key: ValueKey('${log.createdAt?.microsecondsSinceEpoch}'
                            '|${log.action}|${log.subjectId}|$index'),
                        log: log,
                        onTap: () => showAuditLogDetails(context, log),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

/// ورقة الفلتر: النوع، الحدث (يتبع النوع)، وفترة التاريخ.
class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial});

  final AuditLogFilter initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String? _subject = widget.initial.subjectType;
  late String? _action = widget.initial.action;
  late DateTime? _from = widget.initial.dateFrom;
  late DateTime? _to = widget.initial.dateTo;

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
      initialDateRange: _from != null && _to != null
          ? DateTimeRange(start: _from!, end: _to!)
          : null,
    );
    if (picked != null && mounted) {
      setState(() {
        _from = picked.start;
        _to = picked.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final material = MaterialLocalizations.of(context);
    final actions = auditActionsFor(_subject);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        AppSpacing.screen + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.auditLogFilterTitle,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.primaryText,
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String?>(
            initialValue: _subject,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.auditLogSubject),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(l10n.auditLogAll),
              ),
              for (final item in auditSubjects)
                DropdownMenuItem<String?>(
                  value: item,
                  child: Text(auditSubjectLabel(l10n, item)),
                ),
            ],
            onChanged: (value) => setState(() {
              _subject = value;
              if (_action != null && !auditActionsFor(value).contains(_action)) {
                _action = null;
              }
            }),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            key: ValueKey(_subject),
            initialValue: _action,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.auditLogAction),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(l10n.auditLogAll),
              ),
              for (final item in actions)
                DropdownMenuItem<String?>(
                  value: item,
                  child: Text(
                    auditActionLabel(l10n, item),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) => setState(() => _action = value),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.auditLogDateRange,
            style: textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.secondaryText,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedActionButton(
                  label: _from == null || _to == null
                      ? l10n.selectDate
                      : '${material.formatShortDate(_from!)} - '
                          '${material.formatShortDate(_to!)}',
                  icon: Icons.date_range_rounded,
                  onPressed: _pickRange,
                ),
              ),
              if (_from != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => setState(() {
                    _from = null;
                    _to = null;
                  }),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: OutlinedActionButton(
                  label: l10n.resetFilters,
                  icon: Icons.refresh_rounded,
                  onPressed: () =>
                      Navigator.of(context).pop(const AuditLogFilter()),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GradientActionButton(
                  label: l10n.applyFilters,
                  icon: Icons.check_rounded,
                  onPressed: () => Navigator.of(context).pop(
                    AuditLogFilter(
                      action: _action,
                      subjectType: _subject,
                      dateFrom: _from,
                      dateTo: _to,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
