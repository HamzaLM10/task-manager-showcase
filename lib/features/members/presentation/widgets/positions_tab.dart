import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/position.dart';
import '../cubit/items_state.dart';
import '../cubit/positions_cubit.dart';
import '../../../../core/widgets/app_feedback.dart';
import 'members_sheets.dart';
import 'position_tile.dart';
import '../../../../core/widgets/state_views.dart';

class PositionsTab extends StatelessWidget {
  const PositionsTab({super.key, required this.canManage});

  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PositionsCubit>();

    return BlocConsumer<PositionsCubit, ItemsState<Position>>(
      listenWhen: (previous, current) {
        if (current is! ItemsLoaded<Position>) return false;
        final before =
            previous is ItemsLoaded<Position> ? previous.failureTick : 0;
        return current.failureTick > before;
      },
      listener: (context, state) {
        if (state is ItemsLoaded<Position> && state.refreshFailure != null) {
          showFailure(context, state.refreshFailure!);
        }
      },
      builder: (context, state) {
        return RefreshIndicator(
          color: context.colors.primary,
          backgroundColor: context.colors.surface,
          onRefresh: () async {
            await (state is ItemsFailed<Position>
                ? cubit.load()
                : cubit.refresh());
          },
          child: switch (state) {
            ItemsLoading() => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [RowsSkeleton()],
              ),
            ItemsFailed(:final failure) => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  ErrorRetryView(failure: failure, onRetry: cubit.load),
                ],
              ),
            ItemsLoaded(:final items, :final isRefreshing) => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: AppSpacing.section),
                children: [
                  if (isRefreshing)
                    LinearProgressIndicator(
                      minHeight: 3,
                      color: context.colors.accent,
                      backgroundColor: context.colors.surface,
                    ),
                  if (items.isEmpty)
                    EmptyStateView(
                      icon: Icons.work_outline_rounded,
                      message: l10n.positionsEmpty,
                    )
                  else
                    for (final position in items)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screen,
                          0,
                          AppSpacing.screen,
                          12,
                        ),
                        child: PositionTile(
                          key: ValueKey(position.id),
                          position: position,
                          canManage: canManage,
                          onEdit: () => showPositionFormSheet(
                            context,
                            cubit: cubit,
                            existing: position,
                          ),
                          onToggleActive: (value) async {
                            final failure = await cubit.update(
                              position.id,
                              isActive: value,
                            );
                            if (failure != null && context.mounted) {
                              showFailure(context, failure);
                            }
                          },
                        ),
                      ),
                ],
              ),
          },
        );
      },
    );
  }
}
