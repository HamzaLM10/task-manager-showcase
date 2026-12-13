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
import '../../../members/presentation/cubit/items_state.dart';
import '../../domain/entities/archive_document.dart';
import '../cubit/archive_trash_cubit.dart';
import '../widgets/archive_visuals.dart';

/// سلة محذوفات الأرشيف: المستندات المحذوفة تُحفظ 30 يوماً ويمكن استعادتها.
class ArchiveTrashPage extends StatelessWidget {
  const ArchiveTrashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    return BlocProvider<ArchiveTrashCubit>(
      create: (_) => getIt<ArchiveTrashCubit>()..load(),
      child: _TrashView(canRestore: auth.session.tenant.allowsWrites),
    );
  }
}

class _TrashView extends StatefulWidget {
  const _TrashView({required this.canRestore});

  final bool canRestore;

  @override
  State<_TrashView> createState() => _TrashViewState();
}

class _TrashViewState extends State<_TrashView> {
  int? _busyId;

  Future<void> _restore(ArchiveTrashedDocument document) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ArchiveTrashCubit>();
    setState(() => _busyId = document.id);
    final failure = await cubit.restore(document.id);
    if (!mounted) {
      return;
    }
    setState(() => _busyId = null);
    if (failure != null) {
      showFailure(context, failure);
      return;
    }
    showMessage(context, l10n.archiveRestored);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final state = context.watch<ArchiveTrashCubit>().state;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 240,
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
                              l10n.archiveTrashTitle,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.archiveTrashSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: switch (state) {
                    ItemsLoading<ArchiveTrashedDocument>() =>
                      const SingleChildScrollView(child: RowsSkeleton()),
                    ItemsFailed<ArchiveTrashedDocument>(:final failure) =>
                      SingleChildScrollView(
                        child: ErrorRetryView(
                          failure: failure,
                          onRetry: () =>
                              context.read<ArchiveTrashCubit>().load(),
                        ),
                      ),
                    final ItemsLoaded<ArchiveTrashedDocument> loaded =>
                      _buildList(context, loaded),
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    ItemsLoaded<ArchiveTrashedDocument> state,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final items = state.items;

    return Column(
      children: [
        if (state.isRefreshing) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<ArchiveTrashCubit>().refresh(),
            child: items.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 40),
                      EmptyStateView(
                        icon: Icons.delete_outline_rounded,
                        message: l10n.archiveTrashEmpty,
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
                    itemCount: items.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.card),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _TrashCard(
                        key: ValueKey(item.id),
                        document: item,
                        busy: _busyId == item.id,
                        canRestore: widget.canRestore && _busyId == null,
                        onRestore: () => _restore(item),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _TrashCard extends StatelessWidget {
  const _TrashCard({
    super.key,
    required this.document,
    required this.busy,
    required this.canRestore,
    required this.onRestore,
  });

  final ArchiveTrashedDocument document;
  final bool busy;
  final bool canRestore;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final type = document.file.type;
    final tint = fileTypeColor(colors, type);
    final urgent = document.daysUntilPurge <= 3;
    final purgeColor = urgent ? colors.danger : colors.secondaryText;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.card + 2),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: tint.withValues(alpha: 0.16),
                ),
                child: Icon(fileTypeIcon(type), color: tint, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primaryText,
                      ),
                    ),
                    if (document.category != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        document.category!.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.secondaryText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 14, color: purgeColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  [
                    if (document.deletedAt != null)
                      l10n.archiveDeletedOn(
                        formatArchiveDate(context, document.deletedAt),
                      ),
                    l10n.archivePurgeIn(document.daysUntilPurge),
                  ].join('  •  '),
                  style: textTheme.labelSmall?.copyWith(
                    color: purgeColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (canRestore || busy) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: colors.divider),
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Material(
                color: colors.accent.withValues(alpha: 0.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
                child: InkWell(
                  customBorder: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.button),
                  ),
                  onTap: busy ? null : onRestore,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (busy)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          Icon(
                            Icons.restore_from_trash_rounded,
                            size: 18,
                            color: colors.primaryText,
                          ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.archiveRestore,
                          style: textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
