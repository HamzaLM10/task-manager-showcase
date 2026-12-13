import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../projects/presentation/widgets/project_section_card.dart';
import '../../domain/entities/work_report.dart';

/// قسم "المشاريع" أو "المهام" في تفاصيل التقرير: لكل عنصر اسمه وما كتبه
/// الموظف عنه داخل التقرير. الضغط يفتح المشروع أو المهمة إن وُجد [onOpen].
class WorkReportContextCard extends StatelessWidget {
  const WorkReportContextCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
    this.onOpen,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<ReportContext> items;
  final ValueChanged<ReportContext>? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return ProjectSectionCard(
      title: title,
      count: items.length,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 24, color: colors.divider),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onOpen == null ? null : () => onOpen!(items[i]),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.18),
                    ),
                    child: Icon(icon, size: 20, color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].title.isEmpty ? '—' : items[i].title,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].hasNote
                              ? items[i].note!.trim()
                              : l10n.reportNoNote,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.secondaryText,
                            height: 1.5,
                            fontStyle: items[i].hasNote
                                ? FontStyle.normal
                                : FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onOpen != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 8,
                        top: 10,
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: colors.secondaryText,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
