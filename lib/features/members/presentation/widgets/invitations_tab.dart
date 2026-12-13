import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/invitation.dart';
import '../cubit/invitations_cubit.dart';
import '../cubit/items_state.dart';
import 'invitation_actions.dart';
import 'invitation_row.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/state_views.dart';

class InvitationsTab extends StatelessWidget {
  const InvitationsTab({super.key, required this.canManage});

  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final cubit = context.read<InvitationsCubit>();

    return BlocConsumer<InvitationsCubit, ItemsState<Invitation>>(
      listenWhen: (previous, current) {
        if (current is! ItemsLoaded<Invitation>) return false;
        final before =
            previous is ItemsLoaded<Invitation> ? previous.failureTick : 0;
        return current.failureTick > before;
      },
      listener: (context, state) {
        if (state is ItemsLoaded<Invitation> && state.refreshFailure != null) {
          showFailure(context, state.refreshFailure!);
        }
      },
      builder: (context, state) {
        return RefreshIndicator(
          color: colors.primary,
          backgroundColor: colors.surface,
          onRefresh: () async {
            await (state is ItemsFailed<Invitation>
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
                      color: colors.accent,
                      backgroundColor: colors.surface,
                    ),
                  if (items.isEmpty)
                    EmptyStateView(
                      icon: Icons.mail_outline_rounded,
                      message: l10n.invitationsEmpty,
                    )
                  else
                    for (final invitation in items)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screen,
                          0,
                          AppSpacing.screen,
                          12,
                        ),
                        child: Container(
                          key: ValueKey(invitation.id),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius:
                                BorderRadius.circular(AppRadius.card),
                            border: Border.all(color: colors.border),
                          ),
                          child: InvitationRow(
                            invitation: invitation,
                            showStatus: true,
                            onRevoke: canManage && invitation.isPending
                                ? () => confirmAndRevoke(
                                      context,
                                      cubit,
                                      invitation,
                                    )
                                : null,
                          ),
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
