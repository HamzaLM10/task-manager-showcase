import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/project.dart';
import '../../domain/entities/project_enums.dart';
import 'project_progress_ring.dart';
import 'project_section_card.dart';
import 'project_visuals.dart';

/// الجدول الزمني: حلقة النسبة وتاريخا البداية والنهاية والمتبقي.
class ProjectTimelineCard extends StatelessWidget {
  const ProjectTimelineCard({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final locale = Localizations.localeOf(context).toString();
    final format = DateFormat.yMMMd(locale);

    final overdue = project.isOverdueAt(now);
    final accent = overdue ? colors.danger : project.status.color(colors);
    final left = project.daysLeftAt(now);

    String? hint;
    var hintColor = colors.secondaryText;
    if (project.status != ProjectStatus.completed && left != null) {
      if (left < 0) {
        hint = l10n.daysOverdue(-left);
        hintColor = colors.danger;
      } else {
        hint = l10n.daysLeft(left);
      }
    }

    Widget dateRow(String label, DateTime? date) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(color: colors.secondaryText),
          ),
          const SizedBox(height: 2),
          Text(
            date == null ? '—' : format.format(date),
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.primaryText,
            ),
          ),
        ],
      );
    }

    return ProjectSectionCard(
      title: l10n.projectDurationTitle,
      child: Row(
        children: [
          ProjectProgressRing(
            value: project.progressAt(now),
            color: accent,
            size: 88,
            strokeWidth: 8,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                dateRow(l10n.projectStart, project.startDate),
                const SizedBox(height: 12),
                dateRow(l10n.projectEnd, project.endDate),
                if (hint != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    hint,
                    style: textTheme.labelMedium?.copyWith(
                      color: hintColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProjectDescriptionCard extends StatelessWidget {
  const ProjectDescriptionCard({super.key, required this.description});

  final String description;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return ProjectSectionCard(
      title: l10n.projectDescriptionTitle,
      child: Text(
        description,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.primaryText,
              height: 1.5,
            ),
      ),
    );
  }
}

/// الفريق: المنشئ ثم المطوّرون المعيّنون مع مسمياتهم الوظيفية.
class ProjectTeamCard extends StatelessWidget {
  const ProjectTeamCard({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final creator = project.creator;

    Widget caption(String text) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: textTheme.labelMedium?.copyWith(color: colors.secondaryText),
        ),
      );
    }

    return ProjectSectionCard(
      title: l10n.projectTeamTitle,
      count: project.developers.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (creator != null) ...[
            caption(l10n.projectCreatedBy),
            _PersonTile(person: creator),
            const SizedBox(height: 16),
          ],
          caption(l10n.projectDevelopers),
          if (project.developers.isEmpty)
            Text(
              l10n.projectNoTeam,
              style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
            )
          else
            for (var i = 0; i < project.developers.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _PersonTile(person: project.developers[i]),
            ],
        ],
      ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({required this.person});

  final ProjectPerson person;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final position = person.positionName?.trim() ?? '';

    return Row(
      children: [
        MemberAvatar(name: person.name, url: person.avatarUrl, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                person.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.primaryText,
                ),
              ),
              if (position.isNotEmpty)
                Text(
                  position,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
