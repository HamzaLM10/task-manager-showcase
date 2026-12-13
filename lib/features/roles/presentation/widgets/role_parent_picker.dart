import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/role.dart';
import '../../domain/entities/role_tree.dart';

/// اختيار الدور الأب من الشجرة. [roles] هي الأدوار المسموح اختيارها
/// (بدون الدور نفسه وأحفاده عند التعديل). null = تحت الشركة مباشرة.
class RoleParentPicker extends StatelessWidget {
  const RoleParentPicker({
    super.key,
    required this.roles,
    required this.allRoles,
    required this.value,
    required this.onChanged,
    required this.newRoleName,
  });

  final List<Role> roles;
  final List<Role> allRoles;
  final int? value;
  final ValueChanged<int?> onChanged;

  /// اسم الدور قيد الإنشاء لعرضه في المسار الناتج.
  final String newRoleName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final rows = buildRoleRows(roles);

    Role? parent;
    for (final r in allRoles) {
      if (r.id == value) {
        parent = r;
      }
    }
    final path = parent == null ? const <Role>[] : rolePath(allRoles, parent);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.roleParentHint,
          style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.surfaceElevated.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${l10n.roleResultingPath}:',
                style: textTheme.labelMedium?.copyWith(
                  color: colors.secondaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
              _PathPill(label: l10n.rolesCompany),
              for (final r in path) ...[
                _Sep(color: colors.secondaryText),
                _PathPill(label: r.name),
              ],
              _Sep(color: colors.secondaryText),
              _PathPill(
                label: newRoleName.trim().isEmpty
                    ? l10n.roleNameLabel
                    : newRoleName.trim(),
                current: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _OptionRow(
          depth: -1,
          icon: Icons.apartment_rounded,
          title: l10n.rolesCompany,
          subtitle: l10n.rolesCompanyTopLevel,
          selected: value == null,
          onTap: () => onChanged(null),
        ),
        for (final row in rows)
          _OptionRow(
            depth: row.depth,
            icon: row.depth == 0
                ? Icons.groups_rounded
                : Icons.shield_outlined,
            title: row.role.name,
            subtitle: row.role.description,
            selected: value == row.role.id,
            onTap: () => onChanged(row.role.id),
          ),
      ],
    );
  }
}

class _PathPill extends StatelessWidget {
  const _PathPill({required this.label, this.current = false});

  final String label;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: current ? colors.primary : colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: current ? colors.primary : colors.border),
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

class _Sep extends StatelessWidget {
  const _Sep({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.chevron_right_rounded, size: 16, color: color);
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.depth,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  /// -1 للشركة، 0 للأدوار العليا، وهكذا.
  final int depth;
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final indent = (depth + 1) * 18.0;

    return Padding(
      padding: EdgeInsetsDirectional.only(start: indent, bottom: 8),
      child: Material(
        color: selected ? colors.accent.withValues(alpha: 0.16) : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: selected ? colors.accent : colors.border),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(icon, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.primaryText,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.secondaryText,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? colors.primary : colors.secondaryText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
