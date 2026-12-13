import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/dashboard_statistics.dart';

/// بطاقة "إجمالي إنجاز المهام": حلقة نسبة مع ملخص الأرقام.
class CompletionCard extends StatelessWidget {
  const CompletionCard({super.key, required this.tasks});

  final TaskStats tasks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.card + 2),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: tasks.completionRate),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return SizedBox(
                width: 108,
                height: 108,
                child: CustomPaint(
                  painter: _RingPainter(
                    progress: value,
                    track: colors.surfaceElevated.withValues(alpha: 0.6),
                    from: colors.accent,
                    to: isDark ? colors.warning : colors.primary,
                    mirror: isRtl,
                    strokeWidth: 11,
                  ),
                  child: Center(
                    child: Text(
                      '${(value * 100).round()}%',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primaryText,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.bar_chart_rounded, color: colors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.completionTitle,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tasks.total == 0
                      ? l10n.completionNoTasks
                      : l10n.completionOfTotal(tasks.completed, tasks.total),
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MiniChip(
                      label: l10n.overdueCount(tasks.overdue),
                      color: tasks.overdue > 0
                          ? colors.danger
                          : colors.success,
                    ),
                    _MiniChip(
                      label: l10n.unassignedCount(tasks.unassigned),
                      color: tasks.unassigned > 0
                          ? colors.warning
                          : colors.success,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colors.primaryText,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.from,
    required this.to,
    required this.mirror,
    required this.strokeWidth,
  });

  final double progress;
  final Color track;
  final Color from;
  final Color to;
  final bool mirror;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (mirror) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = track,
    );

    if (progress <= 0) {
      return;
    }

    final sweep = math.max(0.01, 2 * math.pi * progress);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: sweep,
        colors: [from, to],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);

    canvas.drawArc(rect, -math.pi / 2, sweep, false, paint);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.track != track ||
        oldDelegate.from != from ||
        oldDelegate.to != to ||
        oldDelegate.mirror != mirror ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
