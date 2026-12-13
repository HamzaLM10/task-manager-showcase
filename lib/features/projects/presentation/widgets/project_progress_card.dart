import 'package:flutter/material.dart';

import '../../../../core/error/failure_l10n.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/project_enums.dart';
import '../../domain/entities/project_task.dart';
import 'project_progress_ring.dart';

/// نسبة إنجاز المهام (مكتملة / قيد التنفيذ / متبقية)، تُحسب محلياً من
/// مهام المشروع. تختلف عن حلقة الهيدر التي تمثل الزمن المنقضي.
class ProjectProgressCard extends StatelessWidget {
  const ProjectProgressCard({
    super.key,
    required this.tasks,
    required this.failure,
    required this.onRetry,
    required this.onViewDetails,
  });

  /// null = قيد التحميل (إن لم يكن [failure] موجوداً).
  final List<ProjectTask>? tasks;
  final Failure? failure;
  final VoidCallback onRetry;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final items = tasks;

    Widget body;
    if (items != null) {
      body = items.isEmpty
          ? Text(
              l10n.completionNoTasks,
              style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
            )
          : _Breakdown(tasks: items);
    } else if (failure != null) {
      body = Row(
        children: [
          Icon(Icons.error_outline_rounded, color: colors.danger, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              failure!.localized(l10n),
              style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      );
    } else {
      body = const SkeletonPulse(
        child: Row(
          children: [
            SkeletonBox(width: 90, height: 90, circle: true),
            SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 140, height: 12),
                  SizedBox(height: 12),
                  SkeletonBox(width: 120, height: 12),
                  SizedBox(height: 12),
                  SkeletonBox(width: 100, height: 12),
                ],
              ),
            ),
          ],
        ),
      );
    }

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
              Icon(Icons.bar_chart_rounded, color: colors.accent, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.projectCompletionTitle,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primaryText,
                  ),
                ),
              ),
              if (items != null && items.isNotEmpty)
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onViewDetails,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.projectViewDetails,
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.secondaryText,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: colors.secondaryText,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          body,
        ],
      ),
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.tasks});

  final List<ProjectTask> tasks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    final total = tasks.length;
    final completed =
        tasks.where((task) => task.status == ProjectStatus.completed).length;
    final inProgress =
        tasks.where((task) => task.status == ProjectStatus.inProgress).length;
    // كل ما سوى المكتملة وقيد التنفيذ (لم تبدأ أو معلّقة) يُعدّ متبقياً.
    final remaining = total - completed - inProgress;

    return Row(
      children: [
        ProjectProgressRing(
          value: total == 0 ? 0 : completed / total,
          color: colors.success,
          size: 92,
          strokeWidth: 9,
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LegendRow(
                color: colors.success,
                icon: Icons.check_rounded,
                text: l10n.completionOfTotal(completed, total),
              ),
              const SizedBox(height: 10),
              _LegendRow(
                color: colors.info,
                icon: Icons.circle,
                text: l10n.projectTasksInProgress(inProgress),
              ),
              const SizedBox(height: 10),
              _LegendRow(
                color: colors.secondaryText,
                icon: Icons.circle_outlined,
                text: l10n.projectTasksRemaining(remaining),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.icon,
    required this.text,
  });

  final Color color;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.primaryText,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}
