import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../projects/domain/entities/project_enums.dart';
import '../../../projects/presentation/widgets/project_visuals.dart';
import '../../domain/entities/task.dart';

/// شريط من ثلاث خانات: تاريخ الانتهاء، الأولوية، الحالة.
class TaskStatsStrip extends StatelessWidget {
  const TaskStatsStrip({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final locale = Localizations.localeOf(context).toString();
    final end = task.endDate;
    final left = task.daysLeftAt(now);
    final overdue = task.isOverdueAt(now);

    String? hint;
    if (task.status != ProjectStatus.completed && left != null) {
      hint = left < 0 ? l10n.daysOverdue(-left) : l10n.daysLeft(left);
    }

    final divider = Container(
      width: 1,
      height: 64,
      color: colors.divider,
    );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _Cell(
            icon: Icons.calendar_month_rounded,
            iconColor: colors.primary,
            label: l10n.projectEnd,
            child: Column(
              children: [
                Text(
                  end == null ? '—' : DateFormat.yMMMd(locale).format(end),
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.primaryText,
                  ),
                ),
                if (hint != null)
                  Text(
                    hint,
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall?.copyWith(
                      color: overdue ? colors.danger : colors.secondaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          divider,
          _Cell(
            icon: Icons.flag_rounded,
            iconColor: task.priority.color(colors),
            label: l10n.projectPriorityLabel,
            child: ProjectPill(
              label: task.priority.label(l10n),
              color: task.priority.color(colors),
            ),
          ),
          divider,
          _Cell(
            icon: task.status.icon,
            iconColor: task.status.color(colors),
            label: l10n.projectStatusLabel,
            child: ProjectPill(
              label: task.status.label(l10n),
              color: task.status.color(colors),
            ),
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.child,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: iconColor),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}
