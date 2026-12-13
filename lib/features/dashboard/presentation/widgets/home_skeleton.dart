import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';

/// هيكل تحميل نابض بدل مؤشر دائري، يطابق تخطيط الصفحة الرئيسية.
class HomeSkeleton extends StatefulWidget {
  const HomeSkeleton({super.key});

  @override
  State<HomeSkeleton> createState() => _HomeSkeletonState();
}

class _HomeSkeletonState extends State<HomeSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final color = Color.lerp(
            colors.surface,
            colors.surfaceElevated,
            _controller.value * 0.7,
          )!;
          Widget box(double height, [double radius = AppRadius.card + 4]) {
            return Container(
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(radius),
              ),
            );
          }

          return Column(
            children: [
              box(122),
              const SizedBox(height: AppSpacing.section - 4),
              box(136),
              const SizedBox(height: AppSpacing.section - 4),
              box(22, 8),
              const SizedBox(height: 10),
              box(66, AppRadius.card),
              const SizedBox(height: 10),
              box(66, AppRadius.card),
              const SizedBox(height: 10),
              box(66, AppRadius.card),
            ],
          );
        },
      ),
    );
  }
}
