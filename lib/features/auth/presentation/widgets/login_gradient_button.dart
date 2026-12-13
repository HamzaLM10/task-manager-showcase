import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';

/// زر الدخول بتدرج بني (Light) / ذهبي (Dark) مع سهم يتبع اتجاه اللغة.
class LoginGradientButton extends StatelessWidget {
  const LoginGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  static const double height = 52;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppRadius.button);

    final begin = isDark
        ? Color.lerp(colors.primary, colors.primaryText, 0.30)!
        : Color.lerp(colors.primary, colors.onPrimary, 0.10)!;
    final end = isDark
        ? Color.lerp(colors.primary, colors.onPrimary, 0.22)!
        : Color.lerp(colors.primary, colors.primaryText, 0.65)!;

    final enabled = onPressed != null || loading;

    // الظل في طبقة خارجية منفصلة، والتدرج داخل Material مقصوص بنفس الزوايا،
    // فلا يظهر مستطيل خلف الزوايا المستديرة.
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: isDark ? 0.20 : 0.32),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [begin, end],
              ),
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: loading ? null : onPressed,
              child: SizedBox(
                height: height,
                width: double.infinity,
                child: Center(
                  child: loading
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: colors.onPrimary,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              label,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 20,
                              color: colors.onPrimary,
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
