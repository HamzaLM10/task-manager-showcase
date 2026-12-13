import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../projects/domain/entities/project.dart';
import '../../../projects/presentation/widgets/project_progress_ring.dart';
import '../../../projects/presentation/widgets/project_visuals.dart';
import '../../domain/entities/task.dart';

/// رأس صفحة تفاصيل المهمة: أيقونة متدرّجة، الحالة والأولوية، العنوان،
/// الوصف المختصر، حلقة الإنجاز (من المسؤولين الذين أنهوا)، ومشروع المهمة
/// إن وُجد، وصور المسؤولين.
class TaskHeader extends StatelessWidget {
  const TaskHeader({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final description = task.description?.trim() ?? '';
    final overdue = task.isOverdueAt(now);
    final ringColor = overdue ? colors.danger : task.status.color(colors);
    final projectName = task.project?.name.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const _TaskLogo(),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ProjectPill(
                        label: task.status.label(l10n),
                        color: task.status.color(colors),
                        icon: task.status.icon,
                      ),
                      if (overdue)
                        ProjectPill(
                          label: l10n.statOverdue,
                          color: colors.danger,
                          icon: Icons.warning_amber_rounded,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleLarge?.copyWith(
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
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ProjectProgressRing(
                  value: task.progress,
                  color: ringColor,
                  size: 74,
                  strokeWidth: 7,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.taskProgressCaption,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
              ],
            ),
          ],
        ),
        if (projectName.isNotEmpty) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.folder_rounded, size: 18, color: colors.accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.taskFormInProject(projectName),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelLarge?.copyWith(
                    color: colors.secondaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (task.assignees.isNotEmpty) ...[
          const SizedBox(height: 14),
          _AvatarStack(people: task.people),
        ],
      ],
    );
  }
}

class _TaskLogo extends StatelessWidget {
  const _TaskLogo();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: 72,
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.accent, colors.primary],
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(
        Icons.check_box_rounded,
        size: 34,
        color: colors.onPrimary,
      ),
    );
  }
}

/// ثلاث صور متراكبة ثم دائرة "+N" لبقية المسؤولين. MemberAvatar يرسم حلقته
/// بنفسه خارج قطر الصورة (حشوة وإطار)، فنحسب حجمه الكلي ولا نقص الإطار.
class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.people});

  final List<ProjectPerson> people;

  static const double _outer = 40;
  static const double _ringExtra = 7;
  static const double _step = 30;
  static const int _maxShown = 3;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shown = people.take(_maxShown).toList();
    final extra = people.length - shown.length;
    final slots = shown.length + (extra > 0 ? 1 : 0);
    final width = _step * (slots - 1) + _outer;

    return SizedBox(
      width: width,
      height: _outer,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < shown.length; i++)
            PositionedDirectional(
              start: i * _step,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.background,
                ),
                child: MemberAvatar(
                  name: shown[i].name,
                  url: shown[i].avatarUrl,
                  size: _outer - _ringExtra,
                ),
              ),
            ),
          if (extra > 0)
            PositionedDirectional(
              start: shown.length * _step,
              child: Container(
                width: _outer,
                height: _outer,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.surfaceElevated,
                  border: Border.all(
                    color: colors.accent.withValues(alpha: 0.7),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  '+$extra',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primaryText,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
