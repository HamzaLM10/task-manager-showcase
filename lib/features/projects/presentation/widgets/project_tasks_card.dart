import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/error/failure_l10n.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/project_task.dart';
import 'project_section_card.dart';
import 'project_visuals.dart';

/// مهام المشروع: هيكل أثناء التحميل، وخطأ مع إعادة محاولة داخل القسم، أو
/// القائمة. الضغط على مهمة يفتح تفاصيلها عبر [onOpenTask].
class ProjectTasksCard extends StatelessWidget {
  const ProjectTasksCard({
    super.key,
    required this.tasks,
    required this.failure,
    required this.onRetry,
    this.onOpenTask,
  });

  /// null = قيد التحميل (إن لم يكن [failure] موجوداً).
  final List<ProjectTask>? tasks;
  final Failure? failure;
  final VoidCallback onRetry;

  /// يفتح تفاصيل المهمة (من الـ router). null = الصفوف غير قابلة للضغط.
  final ValueChanged<ProjectTask>? onOpenTask;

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
              l10n.projectNoTasks,
              style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
            )
          : Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) Divider(height: 20, color: colors.divider),
                  _TaskRow(
                    task: items[i],
                    onTap: onOpenTask == null
                        ? null
                        : () => onOpenTask!(items[i]),
                  ),
                ],
              ],
            );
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
        child: Column(
          children: [
            _TaskSkeletonRow(),
            SizedBox(height: 16),
            _TaskSkeletonRow(),
            SizedBox(height: 16),
            _TaskSkeletonRow(),
          ],
        ),
      );
    }

    return ProjectSectionCard(
      title: l10n.projectTasksTitle,
      count: items?.length,
      child: body,
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.task, this.onTap});

  final ProjectTask task;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = _TaskRowContent(task: task);
    if (onTap == null) {
      return content;
    }
    return Semantics(
      button: true,
      label: task.title,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

class _TaskRowContent extends StatelessWidget {
  const _TaskRowContent({required this.task});

  final ProjectTask task;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final overdue = task.isOverdueAt(DateTime.now());
    final statusColor = task.status.color(colors);
    final end = task.endDate;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.16),
            shape: BoxShape.circle,
          ),
          child: Icon(task.status.icon, size: 18, color: statusColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.primaryText,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ProjectPill(
                    label: task.status.label(l10n),
                    color: statusColor,
                  ),
                  ProjectPill(
                    label: task.priority.label(l10n),
                    color: task.priority.color(colors),
                    icon: Icons.flag_rounded,
                  ),
                  if (end != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 13,
                          color: overdue ? colors.danger : colors.secondaryText,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat.MMMd(locale).format(end),
                          style: textTheme.labelSmall?.copyWith(
                            color:
                                overdue ? colors.danger : colors.secondaryText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TaskSkeletonRow extends StatelessWidget {
  const _TaskSkeletonRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        SkeletonBox(width: 32, height: 32, circle: true),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 160, height: 14),
              SizedBox(height: 8),
              SkeletonBox(width: 110, height: 11),
            ],
          ),
        ),
      ],
    );
  }
}
