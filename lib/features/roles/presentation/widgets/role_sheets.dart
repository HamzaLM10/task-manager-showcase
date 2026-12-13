import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../members/domain/entities/member.dart';
import '../../domain/entities/role.dart';
import '../cubit/member_roles_cubit.dart';
import '../cubit/role_assign_cubit.dart';

const _sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
);

/// ثيم التطبيق يجعل الحد الأدنى للأزرار عرضاً لا نهائياً (Size.fromHeight)،
/// وهذا يجمّد الـ layout إن وُضع الزر داخل Row بلا Expanded. نحدد حجماً أدنى
/// محدوداً لكل زر يقع داخل Row.
final ButtonStyle _compactStyle = OutlinedButton.styleFrom(
  minimumSize: const Size(64, 40),
  padding: const EdgeInsets.symmetric(horizontal: 14),
);

final ButtonStyle _compactFilledStyle = FilledButton.styleFrom(
  minimumSize: const Size(64, 40),
  padding: const EdgeInsets.symmetric(horizontal: 14),
);

Future<T?> _showSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: context.colors.background,
    shape: _sheetShape,
    builder: builder,
  );
}

/// تعيين أعضاء لدور: حفظ فوري عند كل ضغطة (كما في الموقع).
Future<void> showRoleAssignSheet(BuildContext context, Role role) {
  return _showSheet<void>(
    context,
    (_) => BlocProvider<RoleAssignCubit>(
      create: (_) => getIt<RoleAssignCubit>(param1: role.id)..load(),
      child: _AssignBody(role: role),
    ),
  );
}

class _AssignBody extends StatefulWidget {
  const _AssignBody({required this.role});

  final Role role;

  @override
  State<_AssignBody> createState() => _AssignBodyState();
}

class _AssignBodyState extends State<_AssignBody> {
  final TextEditingController _search = TextEditingController();
  bool _onlyAssigned = false;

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

  Future<void> _toggle(Member member) async {
    final failure = await context.read<RoleAssignCubit>().toggle(member);
    if (failure != null && mounted) {
      showFailure(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final state = context.watch<RoleAssignCubit>().state;
    final needle = _search.text.trim().toLowerCase();

    final visible = [
      for (final m in state.members)
        if ((!_onlyAssigned || state.assignedIds.contains(m.id)) &&
            (needle.isEmpty ||
                m.name.toLowerCase().contains(needle) ||
                (m.email ?? '').toLowerCase().contains(needle)))
          m,
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.roleAssignTitle(widget.role.name),
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.roleAssignSubtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
                const SizedBox(height: 14),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: Text(l10n.roleAssignTabAll(state.members.length)),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text(
                        l10n.roleAssignTabAssigned(state.assignedIds.length),
                      ),
                    ),
                  ],
                  selected: {_onlyAssigned},
                  onSelectionChanged: (value) =>
                      setState(() => _onlyAssigned = value.first),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _search,
                  decoration: InputDecoration(
                    hintText: l10n.roleAssignSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.45,
              ),
              child: _list(context, state, visible),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              8,
              AppSpacing.screen,
              AppSpacing.card,
            ),
            child: Row(
              children: [
                Icon(Icons.check_rounded, size: 18, color: colors.success),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.roleAssignSavedInstantly,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: _compactStyle,
                  child: Text(l10n.roleClose),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, RoleAssignState state, List<Member> list) {
    final l10n = AppLocalizations.of(context)!;
    if (state.loading) {
      return const SingleChildScrollView(child: RowsSkeleton());
    }
    final failure = state.failure;
    if (failure != null) {
      return SingleChildScrollView(
        child: ErrorRetryView(
          failure: failure,
          onRetry: () => context.read<RoleAssignCubit>().load(),
        ),
      );
    }
    if (list.isEmpty) {
      return SingleChildScrollView(
        child: EmptyStateView(
          icon: Icons.group_off_rounded,
          message: l10n.roleAssignNoMembers,
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final member = list[index];
        return _AssignRow(
          member: member,
          assigned: state.assignedIds.contains(member.id),
          busy: state.busyIds.contains(member.id),
          onPressed: () => _toggle(member),
        );
      },
    );
  }
}

class _AssignRow extends StatelessWidget {
  const _AssignRow({
    required this.member,
    required this.assigned,
    required this.busy,
    required this.onPressed,
  });

  final Member member;
  final bool assigned;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final position = member.position?.name;

    final Widget action = busy
        ? const SizedBox(
            width: 36,
            height: 36,
            child: Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          )
        : assigned
            ? OutlinedButton.icon(
                onPressed: onPressed,
                style: _compactStyle,
                icon: const Icon(Icons.person_remove_alt_1_rounded, size: 18),
                label: Text(l10n.roleUnassignAction),
              )
            : FilledButton.icon(
                onPressed: onPressed,
                style: _compactFilledStyle,
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: Text(l10n.roleAssignAction),
              );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: assigned
            ? colors.accent.withValues(alpha: 0.12)
            : colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: assigned ? colors.accent : colors.border,
        ),
      ),
      child: Row(
        children: [
          MemberAvatar(name: member.name, url: member.avatarUrl, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primaryText,
                  ),
                ),
                if (position != null && position.isNotEmpty)
                  Text(
                    position,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (member.email != null)
                  Text(
                    member.email!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          action,
        ],
      ),
    );
  }
}

/// أدوار عضو (اختيار متعدد ثم حفظ). يُعيد true إن حُفظت تغييرات.
Future<bool?> showMemberRolesSheet(BuildContext context, Member member) {
  return _showSheet<bool>(
    context,
    (_) => BlocProvider<MemberRolesCubit>(
      create: (_) => getIt<MemberRolesCubit>(param1: member.id)..load(),
      child: _MemberRolesBody(member: member),
    ),
  );
}

class _MemberRolesBody extends StatelessWidget {
  const _MemberRolesBody({required this.member});

  final Member member;

  Future<void> _save(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final failure = await context.read<MemberRolesCubit>().save();
    if (!context.mounted) {
      return;
    }
    if (failure != null) {
      showFailure(context, failure);
      return;
    }
    showMessage(context, l10n.changesSaved);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final state = context.watch<MemberRolesCubit>().state;

    Widget body;
    if (state.loading) {
      body = const SingleChildScrollView(child: RowsSkeleton());
    } else if (state.failure != null) {
      body = SingleChildScrollView(
        child: ErrorRetryView(
          failure: state.failure!,
          onRetry: () => context.read<MemberRolesCubit>().load(),
        ),
      );
    } else if (state.roles.isEmpty) {
      body = SingleChildScrollView(
        child: EmptyStateView(
          icon: Icons.account_tree_outlined,
          message: l10n.rolesEmpty,
        ),
      );
    } else {
      body = ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
        children: [
          for (final role in state.roles)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.trailing,
              value: state.selected.contains(role.id),
              onChanged: state.saving
                  ? null
                  : (_) => context.read<MemberRolesCubit>().toggle(role.id),
              secondary: Icon(Icons.shield_outlined, color: colors.accent),
              title: Text(role.name),
              subtitle: Text(
                l10n.rolePermissionsCount(role.permissions.length),
              ),
            ),
        ],
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    MemberAvatar(
                      name: member.name,
                      url: member.avatarUrl,
                      size: 44,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.memberRolesTitle,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.primaryText,
                            ),
                          ),
                          Text(
                            member.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.memberRolesHint,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.45,
              ),
              child: body,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              8,
              AppSpacing.screen,
              AppSpacing.card,
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: state.saving
                        ? null
                        : () => Navigator.of(context).pop(false),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: state.saving || state.loading || !state.dirty
                        ? null
                        : () => _save(context),
                    child: state.saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : Text(l10n.save),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
