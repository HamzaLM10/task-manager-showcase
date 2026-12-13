import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/project.dart';
import 'project_card.dart';

/// معاينة حية: تعرض المشروع كما ستظهر بطاقته في القائمة أثناء الكتابة.
class ProjectFormPreview extends StatelessWidget {
  const ProjectFormPreview({super.key, required this.project});

  final Project project;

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
          child: ProjectCard(project: project, onTap: () {}),
        ),
      ],
    );
  }
}
