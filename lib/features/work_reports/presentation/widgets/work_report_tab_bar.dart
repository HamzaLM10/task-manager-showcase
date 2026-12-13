import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

enum ReportTab {
  details(Icons.description_outlined),
  comments(Icons.chat_bubble_outline_rounded);

  const ReportTab(this.icon);

  final IconData icon;

  String label(AppLocalizations l10n) {
    return switch (this) {
      ReportTab.details => l10n.projectTabDetails,
      ReportTab.comments => l10n.projectTabComments,
    };
  }
}

/// شريط تبويبات التقرير: المحدد بلون الثيم الأساسي، والبقية شفافة.
class WorkReportTabBar extends StatelessWidget {
  const WorkReportTabBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ReportTab selected;
  final ValueChanged<ReportTab> onSelected;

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
          for (final tab in ReportTab.values)
            Expanded(
              child: Material(
                color:
                    tab == selected ? colors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onSelected(tab),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 4,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            tab.icon,
                            size: 17,
                            color: tab == selected
                                ? colors.onPrimary
                                : colors.secondaryText,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            tab.label(l10n),
                            style: textTheme.labelMedium?.copyWith(
                              color: tab == selected
                                  ? colors.onPrimary
                                  : colors.secondaryText,
                              fontWeight: tab == selected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
