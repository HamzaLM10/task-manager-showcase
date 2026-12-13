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
import '../../domain/entities/archive_category.dart';
import '../../domain/entities/archive_document.dart';
import '../../domain/entities/archive_filter.dart';
import '../cubit/archive_categories_cubit.dart';
import '../cubit/archive_documents_cubit.dart';
import '../widgets/archive_card.dart';
import '../widgets/archive_categories_sheet.dart';
import '../widgets/archive_filter_sheet.dart';
import '../widgets/archive_pill.dart';

/// قائمة الأرشيف الإلكتروني: بحث (من السيرفر) وشرائح التصنيفات وفلتر محلي
/// (الحالة والتواريخ والترتيب) وبطاقات. مسار فرعي داخل الـ shell فيبقى الشريط
/// السفلي ظاهراً.
class ArchivePage extends StatelessWidget {
  const ArchivePage({
    super.key,
    required this.onOpen,
    required this.onNew,
    required this.onOpenTrash,
    required this.onOpenNotifications,
  });

  final void Function(ArchiveDocument document) onOpen;
  final VoidCallback onNew;
  final VoidCallback onOpenTrash;
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    final tenant = auth.session.tenant;
    if (!tenant.hasFeature('electronic_archive')) {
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
    return MultiBlocProvider(
      providers: [
        BlocProvider<ArchiveDocumentsCubit>(
          create: (_) => getIt<ArchiveDocumentsCubit>()..load(),
        ),
        BlocProvider<ArchiveCategoriesCubit>(
          create: (_) => getIt<ArchiveCategoriesCubit>()..load(),
        ),
      ],
      child: _ArchiveView(
        canManage: tenant.allowsWrites,
        onOpen: onOpen,
        onNew: onNew,
        onOpenTrash: onOpenTrash,
        onOpenNotifications: onOpenNotifications,
      ),
    );
  }
}

class _ArchiveView extends StatefulWidget {
  const _ArchiveView({
    required this.canManage,
    required this.onOpen,
    required this.onNew,
    required this.onOpenTrash,
    required this.onOpenNotifications,
  });

  final bool canManage;
  final void Function(ArchiveDocument document) onOpen;
  final VoidCallback onNew;
  final VoidCallback onOpenTrash;
  final VoidCallback onOpenNotifications;

  @override
  State<_ArchiveView> createState() => _ArchiveViewState();
}

class _ArchiveViewState extends State<_ArchiveView> {
  final TextEditingController _search = TextEditingController();
  ArchiveFilter _filter = const ArchiveFilter();

  @override
  void initState() {
    super.initState();
    _search.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _search.removeListener(_onSearchChanged);
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {});
    context.read<ArchiveDocumentsCubit>().setSearch(_search.text);
  }

  Future<void> _openFilter() async {
    final result = await showArchiveFilterSheet(context, current: _filter);
    if (result != null && mounted) {
      setState(() => _filter = result);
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
                              l10n.archiveTitle,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.archiveSubtitle,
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
                    child: Row(
                      children: [
                        Expanded(
                          child: GradientActionButton(
                            label: l10n.archiveNewDocument,
                            icon: Icons.add_rounded,
                            onPressed: widget.onNew,
                          ),
                        ),
                        const SizedBox(width: 10),
                        _SquareAction(
                          icon: Icons.folder_copy_rounded,
                          tooltip: l10n.archiveCategoriesTitle,
                          onTap: () => showArchiveCategoriesSheet(
                            context,
                            cubit: context.read<ArchiveCategoriesCubit>(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _SquareAction(
                          icon: Icons.delete_sweep_rounded,
                          tooltip: l10n.archiveTrashTitle,
                          onTap: widget.onOpenTrash,
                        ),
                      ],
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
                            hintText: l10n.archiveSearchHint,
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
                        color: _filter.hasSheetFilter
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
                              color: _filter.hasSheetFilter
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
                _CategoryChips(
                  selectedId: _filter.categoryId,
                  onSelect: (id) =>
                      setState(() => _filter = _filter.withCategory(id)),
                ),
                const SizedBox(height: 12),
              ],
              body: BlocConsumer<ArchiveDocumentsCubit,
                  ItemsState<ArchiveDocument>>(
                listenWhen: (previous, current) =>
                    current is ItemsLoaded<ArchiveDocument> &&
                    current.refreshFailure != null &&
                    (previous is! ItemsLoaded<ArchiveDocument> ||
                        previous.failureTick != current.failureTick),
                listener: (context, state) {
                  if (state is ItemsLoaded<ArchiveDocument> &&
                      state.refreshFailure != null) {
                    showFailure(context, state.refreshFailure!);
                  }
                },
                builder: (context, state) {
                  return switch (state) {
                    ItemsLoading<ArchiveDocument>() =>
                      const SingleChildScrollView(child: RowsSkeleton()),
                    ItemsFailed<ArchiveDocument>(:final failure) =>
                      SingleChildScrollView(
                        child: ErrorRetryView(
                          failure: failure,
                          onRetry: () =>
                              context.read<ArchiveDocumentsCubit>().load(),
                        ),
                      ),
                    final ItemsLoaded<ArchiveDocument> loaded =>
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

  Widget _buildList(BuildContext context, ItemsLoaded<ArchiveDocument> state) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final list = _filter.apply(state.items);

    return Column(
      children: [
        if (state.isRefreshing) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<ArchiveDocumentsCubit>().refresh(),
            child: list.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 40),
                      EmptyStateView(
                        icon: state.items.isEmpty
                            ? Icons.inventory_2_outlined
                            : Icons.search_off_rounded,
                        message: state.items.isEmpty
                            ? l10n.archiveEmpty
                            : l10n.archiveNoResults,
                      ),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      0,
                      AppSpacing.screen,
                      32,
                    ),
                    // العنصر الأول عدّاد النتائج، ثم البطاقات.
                    itemCount: list.length + 1,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.card),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Text(
                          l10n.archiveCount(list.length),
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: colors.secondaryText,
                                  ),
                        );
                      }
                      final item = list[index - 1];
                      return ArchiveCard(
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

/// شرائح التصنيفات بعدّاد لكل شريحة (يُحسب من القائمة المحمّلة). تُبنى من
/// تصنيفات السيرفر، وإن تعذّر جلبها تُشتق من المستندات نفسها.
class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selectedId, required this.onSelect});

  final int? selectedId;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final docsState = context.watch<ArchiveDocumentsCubit>().state;
    final catsState = context.watch<ArchiveCategoriesCubit>().state;

    final docs = docsState is ItemsLoaded<ArchiveDocument>
        ? docsState.items
        : const <ArchiveDocument>[];
    final categories = catsState is ItemsLoaded<ArchiveCategory>
        ? catsState.items
        : const <ArchiveCategory>[];

    final entries = <({int id, String name})>[];
    if (categories.isNotEmpty) {
      for (final category in categories) {
        entries.add((id: category.id, name: category.name));
      }
    } else {
      final seen = <int>{};
      for (final doc in docs) {
        final ref = doc.category;
        if (ref != null && seen.add(ref.id)) {
          entries.add((id: ref.id, name: ref.name));
        }
      }
    }

    int countOf(int id) => docs.where((d) => d.category?.id == id).length;
    final hasUncategorized = docs.any((d) => d.category == null);

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
        children: [
          ArchivePill(
            label: '${l10n.filterAll} (${docs.length})',
            selected: selectedId == null,
            onTap: () => onSelect(null),
          ),
          for (final entry in entries) ...[
            const SizedBox(width: 8),
            ArchivePill(
              label: '${entry.name} (${countOf(entry.id)})',
              selected: selectedId == entry.id,
              onTap: () => onSelect(entry.id),
            ),
          ],
          if (hasUncategorized) ...[
            const SizedBox(width: 8),
            ArchivePill(
              label: l10n.archiveUncategorized,
              selected: selectedId == archiveUncategorizedId,
              onTap: () => onSelect(archiveUncategorizedId),
            ),
          ],
        ],
      ),
    );
  }
}

class _SquareAction extends StatelessWidget {
  const _SquareAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button + 4),
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button + 4),
          ),
          onTap: onTap,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(icon, color: colors.primary),
          ),
        ),
      ),
    );
  }
}
