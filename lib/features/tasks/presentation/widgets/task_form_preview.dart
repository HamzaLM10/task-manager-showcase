import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/task.dart';
import 'task_card.dart';

/// معاينة حية: تعرض المهمة كما ستظهر بطاقتها في القائمة أثناء الكتابة.
class TaskFormPreview extends StatelessWidget {
  const TaskFormPreview({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Row(
            children: [
              Icon(Icons.visibility_rounded, size: 16, color: colors.accent),
              const SizedBox(width: 6),
              Text(
                l10n.projectFormPreview,
                style: textTheme.labelLarge?.copyWith(
                  color: colors.secondaryText,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        IgnorePointer(
          child: TaskCard(task: task, onTap: () {}),
        ),
      ],
    );
  }
}
