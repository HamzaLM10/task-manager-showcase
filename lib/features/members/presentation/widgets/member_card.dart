import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/member.dart';
import '../../../../core/widgets/member_avatar.dart';

enum MemberAction { changePosition, assignRoles, activate, deactivate, delete }

/// بطاقة عضو في شبكة الأعضاء: الصورة مع نقطة الحالة، الاسم، المسمى، البريد.
class MemberCard extends StatelessWidget {
  const MemberCard({
    super.key,
    required this.member,
    required this.isSelf,
    required this.canManage,
    required this.onAction,
  });

  final Member member;
  final bool isSelf;
  final bool canManage;
  final ValueChanged<MemberAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final positionName = member.position?.name;
    final email = member.email;

    return Opacity(
      opacity: member.isActive ? 1 : 0.72,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card + 2),
          border: Border.all(color: colors.border),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Stack(
          children: [
            SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      MemberAvatar(
                        name: member.name,
                        url: member.avatarUrl,
                        isActive: member.isActive,
                      ),
                      if (isSelf) ...[
                        const SizedBox(width: 8),
                        _Pill(
                          label: l10n.youBadge,
                          background: colors.accent.withValues(alpha: 0.22),
                          foreground: colors.primaryText,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    member.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _PositionChip(name: positionName ?? l10n.noPosition),
                  const SizedBox(height: 8),
                  if (email != null && email.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.mail_outline_rounded,
                          size: 14,
                          color: colors.secondaryText,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.ltr,
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            if (canManage)
              PositionedDirectional(
                end: -8,
                top: -8,
                child: _MenuButton(
                  member: member,
                  isSelf: isSelf,
                  onAction: onAction,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PositionChip extends StatelessWidget {
  const _PositionChip({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.accent.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.work_outline_rounded, size: 14, color: colors.primary),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.member,
    required this.isSelf,
    required this.onAction,
  });

  final Member member;
  final bool isSelf;
  final ValueChanged<MemberAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return PopupMenuButton<MemberAction>(
      padding: EdgeInsets.zero,
      iconSize: 20,
      icon: Icon(Icons.more_vert_rounded, color: colors.secondaryText),
      color: colors.surfaceElevated,
      onSelected: onAction,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: MemberAction.changePosition,
          child: _MenuRow(
            icon: Icons.badge_outlined,
            label: l10n.actionChangePosition,
          ),
        ),
        // أدوار الموظفين فقط (المدير يملك كل الصلاحيات).
        if (member.role == 'employee')
          PopupMenuItem(
            value: MemberAction.assignRoles,
            child: _MenuRow(
              icon: Icons.admin_panel_settings_outlined,
              label: l10n.actionAssignRoles,
            ),
          ),
        // العضو لا يعطّل نفسه ولا يحذفها.
        if (!isSelf)
          PopupMenuItem(
            value: member.isActive
                ? MemberAction.deactivate
                : MemberAction.activate,
            child: _MenuRow(
              icon: member.isActive
                  ? Icons.block_rounded
                  : Icons.check_circle_outline_rounded,
              label: member.isActive
                  ? l10n.actionDeactivate
                  : l10n.actionActivate,
            ),
          ),
        if (!isSelf)
          PopupMenuItem(
            value: MemberAction.delete,
            child: _MenuRow(
              icon: Icons.delete_outline_rounded,
              label: l10n.actionDelete,
              color: colors.danger,
            ),
          ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tint = color ?? colors.primaryText;
    return Row(
      children: [
        Icon(icon, size: 20, color: tint),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: tint)),
      ],
    );
  }
}
