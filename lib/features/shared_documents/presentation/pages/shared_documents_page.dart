import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/action_buttons.dart';
import '../../../../core/widgets/adaptive_page_layout.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/notification_bell_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../members/presentation/cubit/items_state.dart';
import '../../domain/entities/shared_document.dart';
import '../cubit/shared_documents_cubit.dart';
import '../widgets/shared_document_card.dart';
import '../widgets/shared_document_visuals.dart';

enum _AudienceFilter { all, everyone, selected }

/// قائمة الملفات المشتركة: بحث محلي وشرائح نوع الملف وفلتر (الفئة وفترة
/// النشر) وبطاقات. مسار فرعي داخل الـ shell فيبقى الشريط السفلي ظاهراً.
class SharedDocumentsPage extends StatelessWidget {
  const SharedDocumentsPage({
    super.key,
    required this.onOpen,
    required this.onNew,
    required this.onOpenNotifications,
  });

  final void Function(SharedDocument document) onOpen;
  final VoidCallback onNew;
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    final tenant = auth.session.tenant;
    if (!tenant.hasFeature('shared_documents')) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: EmptyStateView(
              icon: Icons.lock_outline_rounded,
              message: l10n.featureUnavailable,
            ),
          ),
        ),
      );
    }
    return BlocProvider<SharedDocumentsCubit>(
      create: (_) => getIt<SharedDocumentsCubit>()..load(),
      child: _SharedDocumentsView(
        canManage: tenant.allowsWrites,
        onOpen: onOpen,
        onNew: onNew,
        onOpenNotifications: onOpenNotifications,
      ),
    );
  }
}

class _SharedDocumentsView extends StatefulWidget {
  const _SharedDocumentsView({
    required this.canManage,
    required this.onOpen,
    required this.onNew,
    required this.onOpenNotifications,
  });

  final bool canManage;
  final void Function(SharedDocument document) onOpen;
  final VoidCallback onNew;
  final VoidCallback onOpenNotifications;

  @override
  State<_SharedDocumentsView> createState() => _SharedDocumentsViewState();
}

class _SharedDocumentsViewState extends State<_SharedDocumentsView> {
  final TextEditingController _search = TextEditingController();
  SharedDocumentCategory? _category;
  _AudienceFilter _audience = _AudienceFilter.all;
  DateTimeRange? _range;

  bool get _hasSheetFilter =>
      _audience != _AudienceFilter.all || _range != null;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<SharedDocument> _visible(List<SharedDocument> items) {
    final needle = _search.text.trim().toLowerCase();
    final range = _range;
    final list = [
      for (final d in items)
        if ((_category == null || d.category == _category) &&
            (_audience == _AudienceFilter.all ||
                (_audience == _AudienceFilter.everyone &&
                    d.audience == SharedDocumentAudience.all) ||
                (_audience == _AudienceFilter.selected &&
                    d.audience == SharedDocumentAudience.selected)) &&
            (range == null || _inRange(d.publishedAt, range)) &&
            (needle.isEmpty ||
                d.title.toLowerCase().contains(needle) ||
                d.fileName.toLowerCase().contains(needle) ||
                (d.description ?? '').toLowerCase().contains(needle)))
          d,
    ];
    // الأحدث نشراً أولاً.
    list.sort((a, b) {
      final x = a.publishedAt;
      final y = b.publishedAt;
      if (x == null || y == null) {
        return b.id.compareTo(a.id);
      }
      return y.compareTo(x);
    });
    return list;
  }

  bool _inRange(DateTime? date, DateTimeRange range) {
    if (date == null) {
      return false;
    }
    final day = DateTime(date.year, date.month, date.day);
    final start = DateTime(range.start.year, range.start.month, range.start.day);
    final end = DateTime(range.end.year, range.end.month, range.end.day);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  Future<void> _openFilter() async {
    final result = await showModalBottomSheet<_FilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _FilterSheet(audience: _audience, range: _range),
    );
    if (result != null && mounted) {
      setState(() {
        _audience = result.audience;
        _range = result.range;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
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
            child: AdaptiveHeaderBody(
              header: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.card,
                    AppSpacing.screen,
                    0,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                              l10n.sharedDocsTitle,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.sharedDocsSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      NotificationBellButton(
                        onPressed: widget.onOpenNotifications,
                      ),
                    ],
                  ),
                ),
                if (widget.canManage) ...[
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: GradientActionButton(
                        label: l10n.newSharedDocument,
                        icon: Icons.add_rounded,
                        onPressed: widget.onNew,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _search,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: l10n.searchSharedDocsHint,
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _search.text.isEmpty
                                ? null
                                : IconButton(
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: _search.clear,
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Material(
                        color: _hasSheetFilter
                            ? colors.primary
                            : colors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.input),
                          side: BorderSide(color: colors.border),
                        ),
                        child: InkWell(
                          customBorder: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.input),
                          ),
                          onTap: _openFilter,
                          child: SizedBox(
                            width: 52,
                            height: 52,
                            child: Icon(
                              Icons.tune_rounded,
                              color: _hasSheetFilter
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
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen,
                    ),
                    children: [
                      _Pill(
                        label: l10n.filterAll,
                        selected: _category == null,
                        onTap: () => setState(() => _category = null),
                      ),
                      for (final category in SharedDocumentCategory.values) ...[
                        const SizedBox(width: 8),
                        _Pill(
                          label: categoryLabel(l10n, category),
                          icon: categoryIcon(category),
                          selected: _category == category,
                          onTap: () => setState(() => _category = category),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
                  body: BlocConsumer<SharedDocumentsCubit,
                      ItemsState<SharedDocument>>(
                    listenWhen: (previous, current) =>
                        current is ItemsLoaded<SharedDocument> &&
                        current.refreshFailure != null &&
                        (previous is! ItemsLoaded<SharedDocument> ||
                            previous.failureTick != current.failureTick),
                    listener: (context, state) {
                      if (state is ItemsLoaded<SharedDocument> &&
                          state.refreshFailure != null) {
                        showFailure(context, state.refreshFailure!);
                      }
                    },
                    builder: (context, state) {
                      return switch (state) {
                        ItemsLoading<SharedDocument>() =>
                          const SingleChildScrollView(child: RowsSkeleton()),
                        ItemsFailed<SharedDocument>(:final failure) =>
                          SingleChildScrollView(
                            child: ErrorRetryView(
                              failure: failure,
                              onRetry: () =>
                                  context.read<SharedDocumentsCubit>().load(),
                            ),
                          ),
                        final ItemsLoaded<SharedDocument> loaded =>
                          _buildList(context, loaded),
                      };
                    },
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, ItemsLoaded<SharedDocument> state) {
    final l10n = AppLocalizations.of(context)!;
    final list = _visible(state.items);

    return Column(
      children: [
        if (state.isRefreshing) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<SharedDocumentsCubit>().refresh(),
            child: list.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 40),
                      EmptyStateView(
                        icon: state.items.isEmpty
                            ? Icons.folder_open_rounded
                            : Icons.search_off_rounded,
                        message: state.items.isEmpty
                            ? l10n.sharedDocsEmpty
                            : l10n.sharedDocsNoResults,
                      ),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      4,
                      AppSpacing.screen,
                      32,
                    ),
                    itemCount: list.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.card),
                    itemBuilder: (context, index) {
                      final item = list[index];
                      return SharedDocumentCard(
                        key: ValueKey(item.id),
                        document: item,
                        onTap: () => widget.onOpen(item),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _FilterResult {
  const _FilterResult(this.audience, this.range);

  final _AudienceFilter audience;
  final DateTimeRange? range;
}

/// ورقة الفلتر: فئة المستلمين وفترة النشر.
class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.audience, required this.range});

  final _AudienceFilter audience;
  final DateTimeRange? range;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late _AudienceFilter _audience = widget.audience;
  late DateTimeRange? _range = widget.range;

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _range,
    );
    if (picked != null && mounted) {
      setState(() => _range = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final locale = MaterialLocalizations.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.screen,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.sharedDocsFilterTitle,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.primaryText,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.announcementStepAudience,
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.secondaryText,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Pill(
                  label: l10n.filterAll,
                  selected: _audience == _AudienceFilter.all,
                  onTap: () => setState(() => _audience = _AudienceFilter.all),
                ),
                _Pill(
                  label: l10n.announcementAudienceAll,
                  icon: Icons.groups_rounded,
                  selected: _audience == _AudienceFilter.everyone,
                  onTap: () =>
                      setState(() => _audience = _AudienceFilter.everyone),
                ),
                _Pill(
                  label: l10n.announcementAudienceSelected,
                  icon: Icons.group_rounded,
                  selected: _audience == _AudienceFilter.selected,
                  onTap: () =>
                      setState(() => _audience = _AudienceFilter.selected),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              l10n.sharedDocsFilterDates,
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
                    label: _range == null
                        ? l10n.selectDate
                        : '${locale.formatShortDate(_range!.start)} - '
                            '${locale.formatShortDate(_range!.end)}',
                    icon: Icons.date_range_rounded,
                    onPressed: _pickRange,
                  ),
                ),
                if (_range != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => setState(() => _range = null),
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
                    onPressed: () => Navigator.of(context).pop(
                      const _FilterResult(_AudienceFilter.all, null),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GradientActionButton(
                    label: l10n.applyFilters,
                    icon: Icons.check_rounded,
                    onPressed: () => Navigator.of(context).pop(
                      _FilterResult(_audience, _range),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected
          ? colors.primary
          : colors.surfaceElevated.withValues(alpha: 0.5),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: selected ? colors.onPrimary : colors.primary,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? colors.onPrimary : colors.primaryText,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
