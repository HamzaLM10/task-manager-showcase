import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../projects/domain/entities/project.dart';
import '../../../projects/domain/entities/project_enums.dart';
import '../../../projects/presentation/widgets/project_progress_ring.dart';
import '../../../projects/presentation/widgets/project_visuals.dart';
import '../../domain/entities/task.dart';

/// بطاقة مهمة: الحالة والأولوية، العنوان والوصف، حلقة الإنجاز (من المسؤولين
/// الذين أنهوا)، تاريخ النهاية والمتبقي، وصور المسؤولين.
class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task, required this.onTap});

  final Task task;
  final VoidCallback onTap;

  static const int _maxAvatars = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final radius = BorderRadius.circular(AppRadius.card + 4);

    final progress = task.progress;
    final overdue = task.isOverdueAt(now);
    final accent = overdue ? colors.danger : task.status.color(colors);
    final description = task.description?.trim() ?? '';

    return Semantics(
      button: true,
      label: task.title,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: radius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ProjectPill(
                      label: task.status.label(l10n),
                      color: task.status.color(colors),
                      icon: task.status.icon,
                    ),
                    ProjectPill(
                      label: task.priority.label(l10n),
                      color: task.priority.color(colors),
                      icon: Icons.flag_rounded,
                    ),
                    if (overdue)
                      ProjectPill(
                        label: l10n.statOverdue,
                        color: colors.danger,
                        icon: Icons.warning_amber_rounded,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.primaryText,
                            ),
                          ),
                          if (description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.secondaryText,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ProjectProgressRing(value: progress, color: accent),
                  ],
                ),
                const SizedBox(height: 12),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return LinearProgressIndicator(
                      value: value,
                      minHeight: 6,
                      color: accent,
                      backgroundColor:
                          colors.surfaceElevated.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(6),
                    );
                  },
                ),
                if (task.assignees.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.taskAssigneesDone(task.doneCount, task.assignees.length),
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 18,
                      color: colors.secondaryText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: _DateInfo(task: task, now: now)),
                    if (task.assignees.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      _AvatarStack(
                        people: task.people,
                        maxVisible: _maxAvatars,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DateInfo extends StatelessWidget {
  const _DateInfo({required this.task, required this.now});

  final Task task;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final end = task.endDate;
    if (end == null) {
      return const SizedBox.shrink();
    }

    final locale = Localizations.localeOf(context).toString();
    final dateText = DateFormat.yMMMd(locale).format(end);

    String? hint;
    Color hintColor = colors.secondaryText;
    final left = task.daysLeftAt(now);
    if (task.status != ProjectStatus.completed && left != null) {
      if (left < 0) {
        hint = l10n.daysOverdue(-left);
        hintColor = colors.danger;
      } else {
        hint = l10n.daysLeft(left);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          dateText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodySmall?.copyWith(
            color: colors.primaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (hint != null)
          Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(color: hintColor),
          ),
      ],
    );
  }
}

/// صور متداخلة للمسؤولين مع عدّاد +N للباقي.
class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.people, required this.maxVisible});

  final List<ProjectPerson> people;
  final int maxVisible;

  static const double _avatar = 26;
  // المقاس الكلي للصورة مع الحلقة (2 + 2 padding و1.5 + 1.5 border).
  static const double _full = _avatar + 7;
  static const double _step = 22;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final visible = people.take(maxVisible).toList();
    final extra = people.length - visible.length;
    final slots = visible.length + (extra > 0 ? 1 : 0);
    final width = _full + (slots - 1) * _step;

    return SizedBox(
      width: width,
      height: _full,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < visible.length; i++)
            PositionedDirectional(
              start: i * _step,
              child: MemberAvatar(
                name: visible[i].name,
                url: visible[i].avatarUrl,
                size: _avatar,
              ),
            ),
          if (extra > 0)
            PositionedDirectional(
              start: visible.length * _step,
              child: Container(
                width: _full,
                height: _full,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.surface, width: 2),
                ),
                child: Text(
                  '+$extra',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
