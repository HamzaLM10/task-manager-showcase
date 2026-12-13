import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/project.dart';
import 'project_progress_ring.dart';
import 'project_visuals.dart';

/// رأس صفحة التفاصيل: شعار المشروع، الحالة، الاسم، الوصف المختصر، حلقة
/// الزمن المنقضي، وصور الفريق. الـ API لا يوفّر صورة غلاف، فالشعار مربع
/// متدرّج بأول حرف من الاسم.
class ProjectHeader extends StatelessWidget {
  const ProjectHeader({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final description = project.description?.trim() ?? '';
    final overdue = project.isOverdueAt(now);
    final ringColor = overdue ? colors.danger : project.status.color(colors);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _ProjectLogo(name: project.name),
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
                        label: project.status.label(l10n),
                        color: project.status.color(colors),
                        icon: project.status.icon,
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
                    project.name,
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
                  value: project.progressAt(now),
                  color: ringColor,
                  size: 74,
                  strokeWidth: 7,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.projectTimeCaption,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
              ],
            ),
          ],
        ),
        if (project.developers.isNotEmpty) ...[
          const SizedBox(height: 14),
          _AvatarStack(people: project.developers),
        ],
      ],
    );
  }
}

class _ProjectLogo extends StatelessWidget {
  const _ProjectLogo({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final trimmed = name.trim();
    final initial =
        trimmed.isEmpty ? '?' : String.fromCharCode(trimmed.runes.first);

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
      child: Text(
        initial.toUpperCase(),
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.onPrimary,
            ),
      ),
    );
  }
}

/// ثلاث صور متراكبة ثم دائرة "+N" لبقية الفريق. MemberAvatar يرسم حلقته
/// بنفسه خارج قطر الصورة (حشوة وإطار)، فنحسب حجمه الكلي ولا نقص الإطار.
class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.people});

  final List<ProjectPerson> people;

  /// القطر الكلي لكل عنصر بعد حلقة MemberAvatar (حشوة 2 + إطار 1.5 من كل جهة).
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
