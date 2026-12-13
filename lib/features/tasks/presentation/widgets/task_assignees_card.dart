import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../projects/domain/entities/project.dart';
import '../../../projects/presentation/widgets/project_section_card.dart';
import '../../../projects/presentation/widgets/project_visuals.dart';
import '../../domain/entities/task.dart';

/// فريق المهمة: المنشئ، ثم كل مسؤول مع حالة إنجازه الخاصة (وتاريخ إنهائه
/// إن وُجد).
class TaskAssigneesCard extends StatelessWidget {
  const TaskAssigneesCard({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final creator = task.creator;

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
      title: l10n.taskAssigneesTitle,
      count: task.assignees.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (creator != null) ...[
            caption(l10n.projectCreatedBy),
            _PersonRow(person: creator),
            const SizedBox(height: 16),
          ],
          caption(l10n.projectDevelopers),
          if (task.assignees.isEmpty)
            Text(
              l10n.taskNoAssignees,
              style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
            )
          else
            for (var i = 0; i < task.assignees.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _PersonRow(
                person: task.assignees[i].person,
                assignee: task.assignees[i],
              ),
            ],
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.person, this.assignee});

  final ProjectPerson person;
  final TaskAssignee? assignee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final position = person.positionName?.trim() ?? '';
    final status = assignee?.status;
    final completedAt = assignee?.completedAt;

    String? subtitle = position.isEmpty ? null : position;
    if (completedAt != null) {
      final date = DateFormat.yMMMd(locale).format(completedAt);
      subtitle = l10n.taskAssigneeDoneOn(date);
    }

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
              if (subtitle != null)
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: completedAt != null
                        ? colors.success
                        : colors.secondaryText,
                  ),
                ),
            ],
          ),
        ),
        if (status != null) ...[
          const SizedBox(width: 8),
          ProjectPill(
            label: status.label(l10n),
            color: status.color(colors),
            icon: status.icon,
          ),
        ],
      ],
    );
  }
}
