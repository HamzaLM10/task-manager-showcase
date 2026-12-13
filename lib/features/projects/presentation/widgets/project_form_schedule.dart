import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// الجدول الزمني: بطاقتا البداية والنهاية على خط زمني يتوسطه عدد الأيام،
/// واختصارات سريعة للمدة. الضغط على أي بطاقة يفتح منتقي الفترة.
class ProjectSchedulePicker extends StatelessWidget {
  const ProjectSchedulePicker({
    super.key,
    required this.range,
    required this.onPick,
    required this.onPreset,
  });

  final DateTimeRange range;
  final VoidCallback onPick;

  /// يضبط النهاية بعد [days] يوماً من البداية الحالية.
  final ValueChanged<int> onPreset;

  /// عدد الأيام شاملاً يومي البداية والنهاية.
  int get days => range.end.difference(range.start).inDays + 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();

    final presets = <(String, int)>[
      (l10n.projectPresetWeek, 7),
      (l10n.projectPresetTwoWeeks, 14),
      (l10n.projectPresetMonth, 30),
      (l10n.projectPresetThreeMonths, 90),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: _DateTile(
                label: l10n.projectStart,
                date: range.start,
                locale: locale,
                icon: Icons.play_circle_outline_rounded,
                onTap: onPick,
              ),
            ),
            SizedBox(
              width: 74,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      key: ValueKey(days),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.accent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l10n.projectDurationDays(days),
                        textAlign: TextAlign.center,
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.primaryText,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  _TimelineLine(color: colors.accent),
                ],
              ),
            ),
            Expanded(
              child: _DateTile(
                label: l10n.projectEnd,
                date: range.end,
                locale: locale,
                icon: Icons.flag_circle_outlined,
                onTap: onPick,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          l10n.projectPresetsLabel,
          style: textTheme.labelMedium?.copyWith(color: colors.secondaryText),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (label, preset) in presets)
              ChoiceChip(
                label: Text(label),
                selected: days == preset,
                onSelected: (_) => onPreset(preset),
                showCheckmark: false,
                selectedColor: colors.primary,
                backgroundColor: colors.inputBackground,
                side: BorderSide(color: colors.border),
                labelStyle: textTheme.labelMedium?.copyWith(
                  color: days == preset ? colors.onPrimary : colors.primaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TimelineLine extends StatelessWidget {
  const _TimelineLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    Widget dot() {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
    }

    return Row(
      children: [
        dot(),
        Expanded(
          child: Container(height: 2, color: color.withValues(alpha: 0.5)),
        ),
        dot(),
      ],
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.label,
    required this.date,
    required this.locale,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final DateTime date;
  final String locale;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(18);

    return Material(
      color: colors.inputBackground,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(borderRadius: radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: colors.accent),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: textTheme.labelMedium?.copyWith(
                      color: colors.secondaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                DateFormat.d(locale).format(date),
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primaryText,
                  height: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                DateFormat.yMMM(locale).format(date),
                style: textTheme.labelMedium?.copyWith(
                  color: colors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
