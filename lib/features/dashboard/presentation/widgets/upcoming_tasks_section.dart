import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/upcoming_task.dart';
import 'task_visuals.dart';

class UpcomingTasksSection extends StatelessWidget {
  const UpcomingTasksSection({
    super.key,
    required this.tasks,
    required this.onViewAll,
    required this.onOpenTask,
  });

  final List<UpcomingTask> tasks;
  final VoidCallback onViewAll;

  /// يفتح تفاصيل المهمة برقمها (التنقل من الـ router).
  final ValueChanged<int> onOpenTask;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.event_note_rounded, color: colors.accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.upcomingTasks,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: onViewAll,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(l10n.viewAll),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (tasks.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.screen),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: colors.border),
            ),
            child: Text(
              l10n.noUpcomingTasks,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.secondaryText,
              ),
            ),
          )
        else
          for (var i = 0; i < tasks.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _TaskTile(task: tasks[i], onTap: () => onOpenTask(tasks[i].id)),
          ],
      ],
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task, required this.onTap});

  final UpcomingTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final priorityColor = task.priority.color(colors);
    final due = task.endDate;
    final isOverdue = due != null && due.isBefore(DateTime.now());

    return Semantics(
      button: true,
      label: task.title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: _tile(context, l10n, colors, textTheme, priorityColor, due, isOverdue),
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    AppLocalizations l10n,
    AppColorTokens colors,
    TextTheme textTheme,
    Color priorityColor,
    DateTime? due,
    bool isOverdue,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card - 2),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.border),
          borderRadius: BorderRadius.circular(AppRadius.card - 2),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 18, 12),
              child: Row(
                children: [
                  Icon(
                    task.status.icon,
                    color: task.status.color(colors),
                    size: 26,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (due != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            _dueLabel(context, l10n, due),
                            style: textTheme.labelMedium?.copyWith(
                              color: isOverdue
                                  ? colors.danger
                                  : colors.secondaryText,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: priorityColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      task.priority.label(l10n),
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.primaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              end: 0,
              top: 0,
              bottom: 0,
              child: Container(width: 5, color: priorityColor),
            ),
          ],
        ),
      ),
    );
  }

  static String _dueLabel(
    BuildContext context,
    AppLocalizations l10n,
    DateTime due,
  ) {
    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(due.year, due.month, due.day);
    final days = dueDay.difference(today).inDays;

    final dayLabel = switch (days) {
      0 => l10n.today,
      1 => l10n.tomorrow,
      _ => DateFormat.MMMd(locale).format(due),
    };
    return '$dayLabel · ${DateFormat.jm(locale).format(due)}';
  }
}
