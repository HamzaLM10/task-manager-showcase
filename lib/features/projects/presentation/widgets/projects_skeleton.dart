import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/state_views.dart';

/// هيكل تحميل بثلاث بطاقات بشكل بطاقة المشروع.
class ProjectsSkeleton extends StatelessWidget {
  const ProjectsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    Widget card() {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.card + 2),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card + 4),
          border: Border.all(color: colors.border),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 96, height: 22, radius: 11),
            SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 140, height: 16),
                      SizedBox(height: 8),
                      SkeletonBox(width: 190, height: 11),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                SkeletonBox(width: 58, height: 58, circle: true),
              ],
            ),
            SizedBox(height: 14),
            SkeletonBox(height: 6, radius: 6),
            SizedBox(height: 14),
            SkeletonBox(width: 120, height: 12),
          ],
        ),
      );
    }

    return SkeletonPulse(
      child: Column(
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            card(),
          ],
        ],
      ),
    );
  }
}
