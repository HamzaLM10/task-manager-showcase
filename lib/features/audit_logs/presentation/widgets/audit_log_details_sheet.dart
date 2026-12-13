import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/audit_log.dart';
import 'audit_visuals.dart';

/// تفاصيل سجل واحد: المنفّذ والحدث والعنصر والوقت، ثم كل تغيير بصيغة
/// قبل ← بعد.
Future<void> showAuditLogDetails(BuildContext context, AuditLog log) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, controller) =>
          _DetailsContent(log: log, controller: controller),
    ),
  );
}

class _DetailsContent extends StatelessWidget {
  const _DetailsContent({required this.log, required this.controller});

  final AuditLog log;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final tone = auditToneColor(colors, log.action);
    final actorName = log.actorName.isEmpty ? l10n.auditSystemActor : log.actorName;
    final position = log.actor?.positionName;

    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        AppSpacing.section,
      ),
      children: [
        Row(
          children: [
            MemberAvatar(
              name: log.actor?.name ?? actorName,
              url: log.actor?.avatarUrl,
              size: 52,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    actorName,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primaryText,
                    ),
                  ),
                  if (position != null)
                    Text(
                      position,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.secondaryText,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tone.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: tone.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Icon(auditToneIcon(log.action), color: tone),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${auditVerbLabel(l10n, log.action)} · '
                  '${auditSubjectLabel(l10n, log.subjectType)}',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _InfoCard(
          rows: [
            if (log.subjectLabel != null)
              _InfoRow(l10n.auditLogSubjectName, log.subjectLabel!),
            _InfoRow(l10n.auditLogRecordId, '#${log.subjectId}'),
            _InfoRow(l10n.auditLogWhen, formatAuditDateTime(context, log.createdAt)),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          l10n.auditLogChanges,
          style: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: colors.primaryText,
          ),
        ),
        const SizedBox(height: 10),
        if (log.changes.isEmpty)
          Text(
            l10n.auditLogNoChanges,
            style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
          )
        else
          for (final change in log.changes) ...[
            _ChangeTile(
              change: change,
              isCreate: log.action.endsWith('.created'),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _InfoRow {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});

  final List<_InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, color: colors.divider),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rows[i].label,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      rows[i].value,
                      textAlign: TextAlign.end,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primaryText,
                      ),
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

class _ChangeTile extends StatelessWidget {
  const _ChangeTile({required this.change, required this.isCreate});

  final AuditChange change;

  /// عند الإنشاء لا معنى لـ "قبل" (كان فارغاً)، فتُعرض القيمة الجديدة وحدها.
  final bool isCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final field = auditFieldLabel(l10n, change.field);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceElevated.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppRadius.input),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (field.isNotEmpty) ...[
            Text(
              field,
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.primaryText,
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (change.isDiff && !isCreate) ...[
            _ValueLine(
              label: l10n.auditLogBefore,
              value: formatAuditValue(context, change.oldValue),
              color: colors.danger,
            ),
            const SizedBox(height: 6),
            _ValueLine(
              label: l10n.auditLogAfter,
              value: formatAuditValue(context, change.newValue),
              color: colors.success,
            ),
          ] else
            _ValueLine(
              label: null,
              value: formatAuditValue(
                context,
                change.hasNew ? change.newValue : change.oldValue,
              ),
              color: colors.primary,
            ),
        ],
      ),
    );
  }
}

class _ValueLine extends StatelessWidget {
  const _ValueLine({
    required this.label,
    required this.value,
    required this.color,
  });

  final String? label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null)
            Text(
              label!,
              style: textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          SelectableText(
            value,
            style: textTheme.bodyMedium?.copyWith(color: colors.primaryText),
          ),
        ],
      ),
    );
  }
}
