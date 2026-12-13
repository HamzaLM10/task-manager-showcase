import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/role_tree.dart';

const double _indent = 24;

/// بطاقة "الشركة" أعلى الشجرة.
class RoleRootTile extends StatelessWidget {
  const RoleRootTile({super.key, required this.rolesCount});

  final int rolesCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.card),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [colors.accent, colors.primary],
              ),
            ),
            child: Icon(
              Icons.apartment_rounded,
              color: colors.onPrimary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.rolesCompany,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.rolesCompanyTopLevel,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$rolesCount',
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// صف دور في الشجرة: خطوط وصل تُرسم خلف البطاقة حسب العمق.
class RoleTreeTile extends StatelessWidget {
  const RoleTreeTile({
    super.key,
    required this.row,
    required this.onTap,
    required this.onToggle,
  });

  final RoleTreeRow row;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: (row.depth + 1) * _indent,
            child: CustomPaint(
              painter: _ConnectorPainter(
                depth: row.depth,
                guides: row.guides,
                isLast: row.isLast,
                color: colors.border,
                isRtl: isRtl,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: _RoleCard(row: row, onTap: onTap, onToggle: onToggle),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.row,
    required this.onTap,
    required this.onToggle,
  });

  final RoleTreeRow row;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final role = row.role;
    final description = role.description;

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card + 4),
        ),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.accent.withValues(alpha: 0.22),
                ),
                child: Icon(
                  row.depth == 0
                      ? Icons.groups_rounded
                      : Icons.shield_outlined,
                  color: colors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      role.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description ?? l10n.roleNoDescription,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.secondaryText,
                        fontStyle:
                            description == null ? FontStyle.italic : null,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _MiniChip(
                          icon: Icons.verified_user_outlined,
                          label:
                              l10n.rolePermissionsCount(role.permissions.length),
                          color: colors.success,
                        ),
                        _MiniChip(
                          icon: Icons.person_outline_rounded,
                          label: l10n.roleMembersCount(role.usersCount),
                          color: colors.secondaryText,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (row.childCount > 0)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: onToggle,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceElevated.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${row.childCount}',
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.primaryText,
                            ),
                          ),
                          Icon(
                            row.collapsed
                                ? Icons.expand_more_rounded
                                : Icons.expand_less_rounded,
                            size: 18,
                            color: colors.primaryText,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: colors.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// يرسم خطوط الوصل بإحداثيات LTR ويقلبها أفقياً في RTL.
class _ConnectorPainter extends CustomPainter {
  const _ConnectorPainter({
    required this.depth,
    required this.guides,
    required this.isLast,
    required this.color,
    required this.isRtl,
  });

  final int depth;
  final List<bool> guides;
  final bool isLast;
  final Color color;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    double x(double value) => isRtl ? size.width - value : value;
    final midY = size.height / 2;

    for (var i = 0; i < guides.length && i < depth; i++) {
      if (guides[i]) {
        final gx = x(i * _indent + _indent / 2);
        canvas.drawLine(Offset(gx, 0), Offset(gx, size.height), paint);
      }
    }

    final ex = x(depth * _indent + _indent / 2);
    canvas.drawLine(
      Offset(ex, 0),
      Offset(ex, isLast ? midY : size.height),
      paint,
    );
    canvas.drawLine(Offset(ex, midY), Offset(x(size.width), midY), paint);
  }

  @override
  bool shouldRepaint(_ConnectorPainter oldDelegate) {
    return oldDelegate.depth != depth ||
        oldDelegate.isLast != isLast ||
        oldDelegate.color != color ||
        oldDelegate.isRtl != isRtl ||
        oldDelegate.guides.length != guides.length ||
        !_sameGuides(oldDelegate.guides);
  }

  bool _sameGuides(List<bool> other) {
    for (var i = 0; i < guides.length; i++) {
      if (guides[i] != other[i]) {
        return false;
      }
    }
    return true;
  }
}
