import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/audit_log.dart';
import 'audit_visuals.dart';

/// بطاقة سجل موجزة: من فعل ماذا وعلى أي عنصر ومتى. التفاصيل (التغييرات
/// قبل/بعد) تُفتح بالضغط في ورقة مستقلة بدل توسيع البطاقة.
class AuditLogCard extends StatelessWidget {
  const AuditLogCard({super.key, required this.log, required this.onTap});

  final AuditLog log;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final tone = auditToneColor(colors, log.action);
    final actorName = log.actorName.isEmpty ? l10n.auditSystemActor : log.actorName;
    final subjectType = auditSubjectLabel(l10n, log.subjectType);
    final label = log.subjectLabel;
    final subject = label == null ? '$subjectType #${log.subjectId}' : '$subjectType: $label';

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card + 2),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card + 2),
        ),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MemberAvatar(
                name: log.actor?.name ?? actorName,
                url: log.actor?.avatarUrl,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      actorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.primaryText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tone.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(auditToneIcon(log.action), size: 14, color: tone),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              auditVerbLabel(l10n, log.action),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelMedium?.copyWith(
                                color: tone,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subject,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 13,
                          color: colors.secondaryText,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            formatAuditDateTime(context, log.createdAt),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.secondaryText,
                            ),
                          ),
                        ),
                        if (log.changes.isNotEmpty) ...[
                          const SizedBox(width: 10),
                          Icon(
                            Icons.compare_arrows_rounded,
                            size: 14,
                            color: colors.secondaryText,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            l10n.auditChangesCount(log.changes.length),
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.secondaryText,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: colors.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
