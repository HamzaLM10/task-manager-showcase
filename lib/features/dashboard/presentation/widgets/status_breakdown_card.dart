import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';

class StatusRowData {
  const StatusRowData({
    required this.label,
    required this.color,
    required this.count,
    this.onTap,
  });

  final String label;
  final Color color;
  final int count;

  /// يجعل الصف قابلاً للضغط (مثلاً: فتح المشاريع بهذه الحالة).
  final VoidCallback? onTap;
}

/// بطاقة توزيع حسب الحالة (المهام، المشاريع، طلبات الموظفين) مثل الموقع.
class StatusBreakdownCard extends StatelessWidget {
  const StatusBreakdownCard({
    super.key,
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.total,
    required this.rows,
    this.banner,
    this.onTap,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final int total;
  final List<StatusRowData> rows;
  final Widget? banner;

  /// عند تمريره تصبح البطاقة قابلة للضغط وتظهر عليها سهم.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    final radius = BorderRadius.circular(AppRadius.card + 4);

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(borderRadius: radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.card + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(AppRadius.small + 2),
                    ),
                    child: Icon(icon, color: iconColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: colors.surfaceElevated.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$total',
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primaryText,
                      ),
                    ),
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right_rounded, color: colors.secondaryText),
                  ],
                ],
              ),
              if (banner != null) ...[
                const SizedBox(height: 14),
                banner!,
              ],
              const SizedBox(height: 16),
              Text(
                l10n.byStatus,
                style: textTheme.labelMedium?.copyWith(color: colors.secondaryText),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _StatusRow(data: rows[i], total: total),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.data, required this.total});

  final StatusRowData data;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fraction =
        total <= 0 ? 0.0 : (data.count / total).clamp(0.0, 1.0).toDouble();

    final radius = BorderRadius.circular(AppRadius.input - 2);
    return Material(
      color: isDark ? colors.backgroundSecondary : colors.background,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.border.withValues(alpha: 0.6)),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(borderRadius: radius),
        onTap: data.onTap,
        child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: data.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  data.label,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.primaryText,
                  ),
                ),
              ),
              Text(
                '${data.count}',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: fraction),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 6,
                color: data.color,
                backgroundColor: colors.surfaceElevated.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(6),
              );
            },
          ),
        ],
      ),
        ),
      ),
    );
  }
}

/// شريط حالة أعلى بطاقة المهام: كل شيء في موعده، أو عدد المتأخرة.
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.text,
    required this.color,
    required this.icon,
  });

  final String text;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.input - 2),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.primaryText,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
