import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/action_buttons.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../members/domain/entities/member.dart';
import '../../domain/entities/permission_catalog.dart';
import '../../domain/entities/role.dart';
import '../../domain/entities/role_tree.dart';
import '../cubit/role_details_cubit.dart';
import '../cubit/role_details_state.dart';
import '../widgets/role_sheets.dart';
import '../widgets/role_visuals.dart';

/// تفاصيل دور: المسار، الصلاحيات الممنوحة، الأعضاء المعيّنون، الأدوار الفرعية،
/// وأزرار التعديل والتعيين والإضافة والحذف.
class RoleDetailsPage extends StatelessWidget {
  const RoleDetailsPage({
    super.key,
    required this.roleId,
    required this.onEdit,
    required this.onAddChild,
    required this.onOpenRole,
  });

  final int roleId;
  final void Function(Role role) onEdit;
  final void Function(Role parent) onAddChild;
  final void Function(Role role) onOpenRole;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    return BlocProvider<RoleDetailsCubit>(
      create: (_) => getIt<RoleDetailsCubit>(param1: roleId)..load(),
      child: _DetailsView(
        canManage: auth.session.tenant.allowsWrites,
        onEdit: onEdit,
        onAddChild: onAddChild,
        onOpenRole: onOpenRole,
      ),
    );
  }
}

class _DetailsView extends StatefulWidget {
  const _DetailsView({
    required this.canManage,
    required this.onEdit,
    required this.onAddChild,
    required this.onOpenRole,
  });

  final bool canManage;
  final void Function(Role role) onEdit;
  final void Function(Role parent) onAddChild;
  final void Function(Role role) onOpenRole;

  @override
  State<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends State<_DetailsView> {
  bool _showAll = false;

  Future<void> _delete(Role role) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<RoleDetailsCubit>();
    final confirmed = await confirmDialog(
      context,
      title: l10n.roleDeleteTitle,
      body: l10n.roleDeleteBody(role.name),
      confirmLabel: l10n.delete,
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final failure = await cubit.delete();
    if (!mounted) {
      return;
    }
    if (failure == null) {
      showMessage(context, l10n.roleDeleted);
      if (context.canPop()) {
        context.pop();
      }
      return;
    }
    // 409: دور له أدوار فرعية أو أعضاء نشطون (يصل كخطأ غير معروف).
    if (failure is UnknownFailure) {
      showMessage(context, l10n.roleDeleteBlocked);
    } else {
      showFailure(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final state = context.watch<RoleDetailsCubit>().state;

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
                        child: Text(
                          l10n.roleDetailsTitle,
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: switch (state) {
                    RoleDetailsLoading() => const SingleChildScrollView(
                        child: RowsSkeleton(),
                      ),
                    RoleDetailsFailed(:final failure) => SingleChildScrollView(
                        child: ErrorRetryView(
                          failure: failure,
                          onRetry: () =>
                              context.read<RoleDetailsCubit>().load(),
                        ),
                      ),
                    final RoleDetailsLoaded loaded => _content(loaded),
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(RoleDetailsLoaded data) {
    final role = data.role;
    final path = rolePath(data.roles, role);
    final children = directChildren(data.roles, role.id);

    return RefreshIndicator(
      onRefresh: () => context.read<RoleDetailsCubit>().load(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          4,
          AppSpacing.screen,
          32,
        ),
        children: [
          _HeaderCard(role: role, path: path),
          const SizedBox(height: AppSpacing.card),
          _PermissionsCard(
            role: role,
            catalog: data.catalog,
            showAll: _showAll,
            onToggleAll: () => setState(() => _showAll = !_showAll),
          ),
          const SizedBox(height: AppSpacing.card),
          _MembersCard(
            members: data.members,
            canManage: widget.canManage,
            onAssign: () => showRoleAssignSheet(context, role),
          ),
          const SizedBox(height: AppSpacing.card),
          _ChildrenCard(
            children: children,
            canManage: widget.canManage,
            onOpen: widget.onOpenRole,
            onAdd: () => widget.onAddChild(role),
          ),
          if (widget.canManage) ...[
            const SizedBox(height: AppSpacing.section),
            _Actions(
              role: role,
              onEdit: () => widget.onEdit(role),
              onAssign: () => showRoleAssignSheet(context, role),
              onAddChild: () => widget.onAddChild(role),
              onDelete: () => _delete(role),
            ),
          ],
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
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
              Expanded(
                child: Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primaryText,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: colors.accent.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$count',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.primaryText,
            ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.role, required this.path});

  final Role role;
  final List<Role> path;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final description = role.description;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.card + 4),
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
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [colors.accent, colors.primary],
                  ),
                ),
                child: Icon(
                  Icons.shield_rounded,
                  size: 32,
                  color: colors.onPrimary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      role.name,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description ?? l10n.roleNoDescription,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.secondaryText,
                        fontStyle:
                            description == null ? FontStyle.italic : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _PathChip(label: l10n.rolesCompany, current: false),
              for (var i = 0; i < path.length; i++) ...[
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: colors.secondaryText,
                ),
                _PathChip(
                  label: path[i].name,
                  current: i == path.length - 1,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _PathChip extends StatelessWidget {
  const _PathChip({required this.label, required this.current});

  final String label;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: current
            ? colors.primary
            : colors.surfaceElevated.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: current ? colors.onPrimary : colors.primaryText,
            ),
      ),
    );
  }
}

class _PermissionsCard extends StatelessWidget {
  const _PermissionsCard({
    required this.role,
    required this.catalog,
    required this.showAll,
    required this.onToggleAll,
  });

  final Role role;
  final PermissionCatalog? catalog;
  final bool showAll;
  final VoidCallback onToggleAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final granted = role.permissions.toSet();

    // مجموعات الكتالوج التي فيها صلاحيات ممنوحة (وما لا يعرفه الكتالوج
    // يُعرض في مجموعة أخيرة بكوده).
    final groups = <({PermissionGroup group, List<PermissionItem> items})>[];
    final known = <String>{};
    for (final group in catalog?.groups ?? const <PermissionGroup>[]) {
      final items = [
        for (final item in group.permissions)
          if (granted.contains(item.code)) item,
      ];
      known.addAll(items.map((i) => i.code));
      if (items.isNotEmpty) {
        groups.add((group: group, items: items));
      }
    }
    final unknown = [
      for (final code in role.permissions)
        if (!known.contains(code)) code,
    ];

    return _Card(
      title: l10n.roleGrantedPermissions,
      trailing: _CountBadge(role.permissions.length),
      child: role.permissions.isEmpty
          ? Text(
              l10n.roleNoPermissions,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.secondaryText,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 14,
                  children: [
                    for (final entry in groups)
                      _FeatureBubble(
                        icon: featureIcon(entry.group.feature),
                        label: groupLabel(l10n, entry.group),
                        count: entry.items.length,
                      ),
                    if (unknown.isNotEmpty)
                      _FeatureBubble(
                        icon: Icons.shield_rounded,
                        label: '…',
                        count: unknown.length,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: onToggleAll,
                    icon: Icon(
                      showAll
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                    ),
                    label: Text(
                      showAll
                          ? l10n.roleHidePermissions
                          : l10n.roleShowPermissions,
                    ),
                  ),
                ),
                if (showAll) ...[
                  for (final entry in groups) ...[
                    const SizedBox(height: 8),
                    Text(
                      groupLabel(l10n, entry.group),
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final item in entry.items)
                      _PermissionLine(label: permissionLabel(l10n, item)),
                  ],
                  for (final code in unknown) _PermissionLine(label: code),
                ],
              ],
            ),
    );
  }
}

class _FeatureBubble extends StatelessWidget {
  const _FeatureBubble({
    required this.icon,
    required this.label,
    required this.count,
  });

  final IconData icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: 74,
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.accent.withValues(alpha: 0.22),
            ),
            child: Icon(icon, color: colors.primary, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: colors.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '($count)',
            style: textTheme.labelSmall?.copyWith(color: colors.secondaryText),
          ),
        ],
      ),
    );
  }
}

class _PermissionLine extends StatelessWidget {
  const _PermissionLine({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline_rounded,
              size: 18, color: colors.success),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.primaryText,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MembersCard extends StatelessWidget {
  const _MembersCard({
    required this.members,
    required this.canManage,
    required this.onAssign,
  });

  final List<Member>? members;
  final bool canManage;
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final list = members;

    Widget body;
    if (list == null) {
      body = const SkeletonPulse(
        child: Row(
          children: [
            SkeletonBox(width: 44, height: 44, circle: true),
            SizedBox(width: 10),
            SkeletonBox(width: 44, height: 44, circle: true),
            SizedBox(width: 10),
            SkeletonBox(width: 44, height: 44, circle: true),
          ],
        ),
      );
    } else if (list.isEmpty) {
      body = Text(
        l10n.roleNoMembers,
        style: textTheme.bodyMedium?.copyWith(color: colors.secondaryText),
      );
    } else {
      const maxShown = 6;
      body = Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final m in list.take(maxShown))
            Tooltip(
              message: m.name,
              child: MemberAvatar(name: m.name, url: m.avatarUrl, size: 44),
            ),
          if (list.length > maxShown)
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.accent.withValues(alpha: 0.2),
              ),
              child: Text(
                '+${list.length - maxShown}',
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primaryText,
                ),
              ),
            ),
        ],
      );
    }

    return _Card(
      title: l10n.roleAssignedMembers,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canManage)
            IconButton(
              tooltip: l10n.roleAssignMembers,
              onPressed: onAssign,
              icon: Icon(Icons.group_add_rounded, color: colors.primary),
            ),
          if (list != null) _CountBadge(list.length),
        ],
      ),
      child: body,
    );
  }
}

class _ChildrenCard extends StatelessWidget {
  const _ChildrenCard({
    required this.children,
    required this.canManage,
    required this.onOpen,
    required this.onAdd,
  });

  final List<Role> children;
  final bool canManage;
  final void Function(Role role) onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return _Card(
      title: l10n.roleChildRoles,
      trailing: _CountBadge(children.length),
      child: children.isEmpty
          ? Text(
              l10n.roleNoChildren,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.secondaryText,
              ),
            )
          : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final child in children)
                  ActionChip(
                    avatar: Icon(
                      Icons.person_outline_rounded,
                      size: 18,
                      color: colors.primary,
                    ),
                    label: Text(child.name),
                    onPressed: () => onOpen(child),
                  ),
              ],
            ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.role,
    required this.onEdit,
    required this.onAssign,
    required this.onAddChild,
    required this.onDelete,
  });

  final Role role;
  final VoidCallback onEdit;
  final VoidCallback onAssign;
  final VoidCallback onAddChild;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedActionButton(
            label: l10n.roleEdit,
            icon: Icons.edit_rounded,
            onPressed: onEdit,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedActionButton(
                label: l10n.roleAssignMembers,
                icon: Icons.group_add_rounded,
                onPressed: onAssign,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GradientActionButton(
                label: l10n.roleAddChild,
                icon: Icons.add_rounded,
                onPressed: onAddChild,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: onDelete,
          style: TextButton.styleFrom(foregroundColor: colors.danger),
          icon: const Icon(Icons.delete_outline_rounded),
          label: Text(l10n.roleDelete),
        ),
      ],
    );
  }
}
