import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/project_enums.dart';

extension ProjectStatusVisuals on ProjectStatus {
  /// نفس ألوان بطاقة المشاريع في الرئيسية حتى تتسق الشاشتان.
  Color color(AppColorTokens colors) {
    return switch (this) {
      ProjectStatus.notStarted => colors.warning,
      ProjectStatus.inProgress => colors.info,
      ProjectStatus.blocked => colors.danger,
      ProjectStatus.completed => colors.success,
    };
  }

  IconData get icon {
    return switch (this) {
      ProjectStatus.notStarted => Icons.radio_button_unchecked_rounded,
      ProjectStatus.inProgress => Icons.play_arrow_rounded,
      ProjectStatus.blocked => Icons.pause_rounded,
      ProjectStatus.completed => Icons.check_rounded,
    };
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      ProjectStatus.notStarted => l10n.statusNotStarted,
      ProjectStatus.inProgress => l10n.statusInProgress,
      ProjectStatus.blocked => l10n.statusBlocked,
      ProjectStatus.completed => l10n.statusCompleted,
    };
  }
}

extension ProjectPriorityVisuals on ProjectPriority {
  Color color(AppColorTokens colors) {
    return switch (this) {
      ProjectPriority.urgent || ProjectPriority.high => colors.danger,
      ProjectPriority.medium => colors.warning,
      ProjectPriority.low => colors.info,
    };
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      ProjectPriority.urgent => l10n.priorityUrgent,
      ProjectPriority.high => l10n.priorityHigh,
      ProjectPriority.medium => l10n.priorityMedium,
      ProjectPriority.low => l10n.priorityLow,
    };
  }
}

/// شارة صغيرة بنص وأيقونة اختيارية (الحالة، الأولوية، متأخر).
class ProjectPill extends StatelessWidget {
  const ProjectPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.primaryText,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
