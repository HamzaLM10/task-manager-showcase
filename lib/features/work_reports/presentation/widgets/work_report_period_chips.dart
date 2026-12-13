import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import 'work_report_visuals.dart';

/// شرائح الفترة (الكل، اليوم، هذا الأسبوع، هذا الشهر).
class WorkReportPeriodChips extends StatelessWidget {
  const WorkReportPeriodChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ReportPeriod selected;
  final ValueChanged<ReportPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: ReportPeriod.values.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final period = ReportPeriod.values[index];
          final isSelected = period == selected;
          return Material(
            color: isSelected ? colors.primary : colors.surface,
            shape: StadiumBorder(
              side: BorderSide(
                color: isSelected ? colors.primary : colors.border,
              ),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => onSelected(period),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: Text(
                    period.label(l10n),
                    style: textTheme.labelLarge?.copyWith(
                      color: isSelected
                          ? colors.onPrimary
                          : colors.secondaryText,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
