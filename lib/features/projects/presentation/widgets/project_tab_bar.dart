import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

enum ProjectTab {
  details(Icons.description_outlined),
  tasks(Icons.checklist_rounded),
  comments(Icons.chat_bubble_outline_rounded),
  media(Icons.photo_library_outlined);

  const ProjectTab(this.icon);

  final IconData icon;

  String label(AppLocalizations l10n) {
    return switch (this) {
      ProjectTab.details => l10n.projectTabDetails,
      ProjectTab.tasks => l10n.projectTabTasks,
      ProjectTab.comments => l10n.projectTabComments,
      ProjectTab.media => l10n.projectTabMedia,
    };
  }
}

/// شريط التبويبات: المحدد بلون الثيم الأساسي، والبقية شفافة.
class ProjectTabBar extends StatelessWidget {
  const ProjectTabBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ProjectTab selected;
  final ValueChanged<ProjectTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          for (final tab in ProjectTab.values)
            Expanded(
              child: _TabItem(
                label: tab.label(l10n),
                icon: tab.icon,
                isSelected: tab == selected,
                onTap: () => onSelected(tab),
                textStyle: textTheme.labelMedium,
              ),
            ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    required this.textStyle,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = isSelected ? colors.onPrimary : colors.secondaryText;

    return Material(
      color: isSelected ? colors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 17, color: foreground),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: textStyle?.copyWith(
                    color: foreground,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
