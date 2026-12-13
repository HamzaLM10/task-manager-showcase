import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/dashboard_statistics.dart';

/// بطاقة الأرقام الأربعة العلوية: المشاريع، المكتملة، المتأخرة، الموظفون.
/// [onEmployeesTap] يفتح صفحة الأعضاء عند الضغط على رقم الموظفين، و
/// [onProjectsTap] يفتح تبويب المشاريع عند الضغط على رقم المشاريع.
class StatsSummaryCard extends StatelessWidget {
  const StatsSummaryCard({
    super.key,
    required this.statistics,
    this.onEmployeesTap,
    this.onProjectsTap,
  });

  final DashboardStatistics statistics;
  final VoidCallback? onEmployeesTap;
  final VoidCallback? onProjectsTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    final tiles = [
      _StatTile(
        icon: Icons.folder_rounded,
        color: colors.accent,
        value: statistics.projects.total,
        label: l10n.statProjects,
        onTap: onProjectsTap,
      ),
      _StatTile(
        icon: Icons.check_circle_rounded,
        color: colors.success,
        value: statistics.tasks.completed,
        label: l10n.statCompleted,
      ),
      _StatTile(
        icon: Icons.priority_high_rounded,
        color: colors.warning,
        value: statistics.tasks.overdue,
        label: l10n.statOverdue,
      ),
      _StatTile(
        icon: Icons.groups_rounded,
        color: colors.info,
        value: statistics.employees.total,
        label: l10n.statEmployees,
        onTap: onEmployeesTap,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppRadius.card + 6),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: tiles[i]),
          ],
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final int value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppRadius.card - 2);

    return Semantics(
      label: '$label: $value',
      button: onTap != null,
      excludeSemantics: true,
      child: Material(
        color: isDark ? colors.surface : colors.background,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: colors.border.withValues(alpha: 0.7)),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: radius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Column(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$value',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primaryText,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: textTheme.labelMedium?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
