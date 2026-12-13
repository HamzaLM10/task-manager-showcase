import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/upcoming_task.dart';

extension TaskPriorityVisuals on TaskPriority {
  Color color(AppColorTokens colors) {
    return switch (this) {
      TaskPriority.urgent || TaskPriority.high => colors.danger,
      TaskPriority.medium => colors.warning,
      TaskPriority.low => colors.info,
    };
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      TaskPriority.urgent => l10n.priorityUrgent,
      TaskPriority.high => l10n.priorityHigh,
      TaskPriority.medium => l10n.priorityMedium,
      TaskPriority.low => l10n.priorityLow,
    };
  }
}

extension TaskStatusVisuals on TaskStatus {
  Color color(AppColorTokens colors) {
    return switch (this) {
      TaskStatus.notStarted => colors.warning,
      TaskStatus.inProgress => colors.info,
      TaskStatus.blocked => colors.danger,
      TaskStatus.completed => colors.success,
    };
  }

  IconData get icon {
    return switch (this) {
      TaskStatus.notStarted => Icons.radio_button_unchecked_rounded,
      TaskStatus.inProgress => Icons.timelapse_rounded,
      TaskStatus.blocked => Icons.pause_circle_outline_rounded,
      TaskStatus.completed => Icons.check_circle_rounded,
    };
  }
}
