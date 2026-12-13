import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/work_report.dart';
import 'work_report_visuals.dart';

/// رأس تفاصيل التقرير: صورة الكاتب واسمه ومسماه، تاريخ الإنشاء، وحبّات
/// النوع (عام أو عدد المشاريع والمهام).
class WorkReportHeader extends StatelessWidget {
  const WorkReportHeader({super.key, required this.report});

  final WorkReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final position = report.author.positionName?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            MemberAvatar(
              name: report.author.name,
              url: report.author.avatarUrl,
              size: 64,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.reportCreatedBy,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    report.author.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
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
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 15,
              color: colors.accent,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${l10n.reportCreatedAt}: '
                '${formatReportDate(context, report.createdAt)}',
                style: textTheme.labelLarge?.copyWith(
                  color: colors.secondaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (report.isGeneral) const GeneralReportPill(),
            if (report.projects.isNotEmpty)
              _CountPill(
                icon: Icons.folder_rounded,
                color: colors.accent,
                label: l10n.reportProjectsCount(report.projects.length),
              ),
            if (report.tasks.isNotEmpty)
              _CountPill(
                icon: Icons.check_circle_outline_rounded,
                color: colors.info,
                label: l10n.reportTasksCount(report.tasks.length),
              ),
          ],
        ),
      ],
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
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
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.primaryText,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
