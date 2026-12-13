import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// حلقة نسبة الإنجاز مع الرقم في وسطها، تتحرك عند الظهور.
class ProjectProgressRing extends StatelessWidget {
  const ProjectProgressRing({
    super.key,
    required this.value,
    required this.color,
    this.size = 58,
    this.strokeWidth = 5,
  });

  /// من 0 إلى 1.
  final double value;
  final Color color;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = size >= 70 ? textTheme.titleMedium : textTheme.labelLarge;

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: value),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, animated, _) {
          return Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  value: animated,
                  strokeWidth: strokeWidth,
                  strokeCap: StrokeCap.round,
                  color: color,
                  backgroundColor:
                      colors.surfaceElevated.withValues(alpha: 0.55),
                ),
              ),
              Text(
                '${(value * 100).round()}%',
                style: labelStyle?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primaryText,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
