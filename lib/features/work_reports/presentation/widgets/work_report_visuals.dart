import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../projects/presentation/widgets/project_visuals.dart';

/// فترة الإنشاء لتصفية القائمة محلياً.
enum ReportPeriod {
  all,
  today,
  week,
  month;

  String label(AppLocalizations l10n) {
    return switch (this) {
      ReportPeriod.all => l10n.filterAll,
      ReportPeriod.today => l10n.reportsToday,
      ReportPeriod.week => l10n.reportsThisWeek,
      ReportPeriod.month => l10n.reportsThisMonth,
    };
  }

  /// [firstDayOfWeek]: 0 = الأحد ... 6 = السبت (من MaterialLocalizations).
  bool matches(DateTime? date, DateTime now, int firstDayOfWeek) {
    if (this == ReportPeriod.all) {
      return true;
    }
    if (date == null) {
      return false;
    }
    final today = DateTime(now.year, now.month, now.day);
    final start = switch (this) {
      ReportPeriod.today => today,
      ReportPeriod.week => today.subtract(
          Duration(days: ((now.weekday % 7) - firstDayOfWeek + 7) % 7),
        ),
      ReportPeriod.month => DateTime(now.year, now.month),
      ReportPeriod.all => today,
    };
    return !date.isBefore(start);
  }
}

/// "Dec 1, 2026, 12:12 PM" بلغة التطبيق، أو "—" إن غاب التاريخ.
String formatReportDate(BuildContext context, DateTime? date) {
  if (date == null) {
    return '—';
  }
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.yMMMd(locale).add_jm().format(date);
}

/// حبّة "تقرير عام" لتقرير بلا مشروع أو مهمة.
class GeneralReportPill extends StatelessWidget {
  const GeneralReportPill({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return ProjectPill(
      label: l10n.reportGeneral,
      color: colors.secondaryText,
      icon: Icons.public_rounded,
    );
  }
}

/// حبّة مشروع (مجلد، بلون الـ accent).
class ReportProjectPill extends StatelessWidget {
  const ReportProjectPill({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return _ClippedPill(
      name: name,
      color: context.colors.accent,
      icon: Icons.folder_rounded,
    );
  }
}

/// حبّة مهمة (علامة صح، بلون info).
class ReportTaskPill extends StatelessWidget {
  const ReportTaskPill({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return _ClippedPill(
      name: name,
      color: context.colors.info,
      icon: Icons.check_circle_outline_rounded,
    );
  }
}

class _ClippedPill extends StatelessWidget {
  const _ClippedPill({
    required this.name,
    required this.color,
    required this.icon,
  });

  final String name;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 220),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                name.isEmpty ? '—' : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.primaryText,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
