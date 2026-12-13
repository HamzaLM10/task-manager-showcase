import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';

/// ورقة الإضافة السريعة: المهمة تفتح نموذج مهمة مستقلة، والمشروع نموذج مشروع.
Future<void> showQuickAddSheet(
  BuildContext context, {
  required VoidCallback onNewProject,
  required bool canCreateProject,
  required VoidCallback onNewTask,
  required bool canCreateTask,
}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => _QuickAddSheet(
      canCreateProject: canCreateProject,
      onNewProject: () {
        Navigator.of(sheetContext).pop();
        onNewProject();
      },
      canCreateTask: canCreateTask,
      onNewTask: () {
        Navigator.of(sheetContext).pop();
        onNewTask();
      },
    ),
  );
}

class _QuickAddSheet extends StatelessWidget {
  const _QuickAddSheet({
    required this.canCreateProject,
    required this.onNewProject,
    required this.canCreateTask,
    required this.onNewTask,
  });

  final bool canCreateProject;
  final VoidCallback onNewProject;
  final bool canCreateTask;
  final VoidCallback onNewTask;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.screen,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.quickAddTitle,
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (canCreateTask)
              _Option(
                icon: Icons.check_box_rounded,
                label: l10n.quickAddTask,
                onTap: onNewTask,
              ),
            if (canCreateProject) ...[
              if (canCreateTask) const SizedBox(height: 10),
              _Option(
                icon: Icons.folder_rounded,
                label: l10n.quickAddProject,
                onTap: onNewProject,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.label,
    this.soonLabel,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? soonLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    final radius = BorderRadius.circular(AppRadius.card);
    return Opacity(
      opacity: onTap == null ? 0.75 : 1,
      child: Material(
        color: colors.backgroundSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: radius),
          onTap: onTap,
          child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Row(
          children: [
            Icon(icon, color: colors.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: textTheme.titleSmall)),
            if (soonLabel != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  soonLabel!,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            else
              Icon(Icons.chevron_right_rounded, color: colors.secondaryText),
          ],
        ),
          ),
        ),
      ),
    );
  }
}
