import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/invitation.dart';
import '../../domain/entities/member.dart';
import '../../domain/entities/position.dart';
import '../cubit/invitations_cubit.dart';
import '../cubit/items_state.dart';
import '../cubit/members_cubit.dart';
import '../cubit/positions_cubit.dart';
import 'invitation_actions.dart';
import 'member_card.dart';
import '../../../../core/widgets/app_feedback.dart';
import 'members_sheets.dart';
import '../../../roles/presentation/widgets/role_sheets.dart';
import 'pending_invitations_card.dart';
import '../../../../core/widgets/state_views.dart';

/// تبويب الأعضاء: بحث + فلتر + شبكة بطاقات + ملخص الدعوات المعلّقة.
class MembersTab extends StatefulWidget {
  const MembersTab({
    super.key,
    required this.canManage,
    required this.currentEmail,
    required this.onViewAllInvitations,
  });

  final bool canManage;
  final String? currentEmail;
  final VoidCallback onViewAllInvitations;

  @override
  State<MembersTab> createState() => _MembersTabState();
}

class _MembersTabState extends State<MembersTab> {
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;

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
        context.read<MembersCubit>().setQuery(value);
      }
    });
  }

  Future<void> _openFilter() async {
    final cubit = context.read<MembersCubit>();
    final result = await showMemberFilterSheet(context, current: cubit.filter);
    if (result != null && mounted) {
      await cubit.setFilter(result);
      if (mounted) {
        setState(() {});
      }
    }
  }

  bool _isSelf(Member member) {
    final mine = widget.currentEmail?.trim().toLowerCase();
    final theirs = member.email?.trim().toLowerCase();
    return mine != null && mine.isNotEmpty && mine == theirs;
  }

  Future<void> _onAction(Member member, MemberAction action) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<MembersCubit>();

    switch (action) {
      case MemberAction.changePosition:
        await _changePosition(member);
      case MemberAction.assignRoles:
        await showMemberRolesSheet(context, member);
      case MemberAction.activate:
        final activateFailure = await cubit.setActive(member, true);
        if (!mounted) return;
        _report(l10n.changesSaved, activateFailure);
      case MemberAction.deactivate:
        final confirmedDeactivate = await confirmDialog(
          context,
          title: l10n.deactivateMemberTitle,
          body: l10n.deactivateMemberBody(member.name),
          confirmLabel: l10n.deactivate,
          destructive: true,
        );
        if (!confirmedDeactivate || !mounted) return;
        final deactivateFailure = await cubit.setActive(member, false);
        if (!mounted) return;
        _report(l10n.changesSaved, deactivateFailure);
      case MemberAction.delete:
        final confirmedDelete = await confirmDialog(
          context,
          title: l10n.deleteMemberTitle,
          body: l10n.deleteMemberBody(member.name),
          confirmLabel: l10n.delete,
          destructive: true,
        );
        if (!confirmedDelete || !mounted) return;
        final deleteFailure = await cubit.remove(member);
        if (!mounted) return;
        _report(l10n.memberDeleted, deleteFailure);
    }
  }

  void _report(String successMessage, Failure? failure) {
    if (failure == null) {
      showMessage(context, successMessage);
    } else {
      showFailure(context, failure);
    }
  }

  Future<void> _changePosition(Member member) async {
    final l10n = AppLocalizations.of(context)!;
    final members = context.read<MembersCubit>();
    final positionsState = context.read<PositionsCubit>().state;

    if (positionsState is! ItemsLoaded<Position>) {
      showMessage(context, l10n.errorUnknown);
      return;
    }
    // المسمى الحالي يبقى ظاهراً حتى لو عُطّل لاحقاً.
    final options = positionsState.items
        .where((p) => p.isActive || p.id == member.position?.id)
        .toList();

    final pick = await showPositionPickerSheet(
      context,
      positions: options,
      currentId: member.position?.id,
    );
    if (pick == null || !mounted || pick.positionId == member.position?.id) {
      return;
    }
    final failure = await members.changePosition(member, pick.positionId);
    if (!mounted) return;
    _report(l10n.changesSaved, failure);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MembersCubit>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: _SearchRow(
            controller: _search,
            onChanged: _onSearchChanged,
            onFilter: _openFilter,
            filterActive: !cubit.filter.isEmpty,
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: BlocConsumer<MembersCubit, ItemsState<Member>>(
            listenWhen: (previous, current) {
              if (current is! ItemsLoaded<Member>) return false;
              final before =
                  previous is ItemsLoaded<Member> ? previous.failureTick : 0;
              return current.failureTick > before;
            },
            listener: (context, state) {
              if (state is ItemsLoaded<Member> &&
                  state.refreshFailure != null) {
                showFailure(context, state.refreshFailure!);
              }
            },
            builder: (context, state) {
              return RefreshIndicator(
                color: context.colors.primary,
                backgroundColor: context.colors.surface,
                onRefresh: () async {
                  await (state is ItemsFailed<Member>
                      ? cubit.load()
                      : cubit.refresh());
                },
                child: switch (state) {
                  ItemsLoading() => ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [MembersGridSkeleton()],
                    ),
                  ItemsFailed(:final failure) => ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        ErrorRetryView(failure: failure, onRetry: cubit.load),
                      ],
                    ),
                  ItemsLoaded(:final items, :final isRefreshing) =>
                    _buildLoaded(context, items, isRefreshing),
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    List<Member> items,
    bool isRefreshing,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<MembersCubit>();
    final hasFilter = !cubit.filter.isEmpty || _search.text.trim().isNotEmpty;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (isRefreshing)
          SliverToBoxAdapter(
            child: LinearProgressIndicator(
              minHeight: 3,
              color: context.colors.accent,
              backgroundColor: context.colors.surface,
            ),
          ),
        if (items.isEmpty)
          SliverToBoxAdapter(
            child: EmptyStateView(
              icon: Icons.groups_rounded,
              message: hasFilter ? l10n.membersNoResults : l10n.membersEmpty,
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 188,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final member = items[index];
                return MemberCard(
                  key: ValueKey(member.id),
                  member: member,
                  isSelf: _isSelf(member),
                  canManage: widget.canManage,
                  onAction: (action) => _onAction(member, action),
                );
              },
            ),
          ),
        SliverToBoxAdapter(
          child: BlocBuilder<InvitationsCubit, ItemsState<Invitation>>(
            builder: (context, state) {
              if (state is! ItemsLoaded<Invitation>) {
                return const SizedBox.shrink();
              }
              final pending = state.items.where((i) => i.isPending).toList();
              if (pending.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.section,
                  AppSpacing.screen,
                  0,
                ),
                child: PendingInvitationsCard(
                  invitations: pending,
                  onViewAll: widget.onViewAllInvitations,
                  onRevoke: widget.canManage
                      ? (invitation) => confirmAndRevoke(
                            context,
                            context.read<InvitationsCubit>(),
                            invitation,
                          )
                      : null,
                ),
              );
            },
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.section)),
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
              hintText: l10n.searchMembersHint,
              prefixIcon: Icon(Icons.search_rounded, color: colors.secondaryText),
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
          message: l10n.filterTitle,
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
