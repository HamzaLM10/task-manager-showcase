import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

enum TicketButtonTone { primary, danger, soft }

/// أزرار صغيرة أنيقة لقرارات الطلبات (حبة). مبنية بـ Material + InkWell
/// وليس بأزرار Material، لأن حجم أزرار الثيم الأدنى لا نهائي العرض ويجمّد
/// الـ layout داخل Row. [filled] = true للزر المملوء، وإلا بحدّ فقط.
class TicketButton extends StatelessWidget {
  const TicketButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tone = TicketButtonTone.primary,
    this.filled = false,
    this.loading = false,
    this.height = 40,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final TicketButtonTone tone;
  final bool filled;
  final bool loading;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accentColor = switch (tone) {
      TicketButtonTone.primary => colors.primary,
      TicketButtonTone.danger => colors.danger,
      TicketButtonTone.soft => colors.primary,
    };

    final Color background;
    final Color foreground;
    final Color borderColor;
    switch (tone) {
      case TicketButtonTone.soft:
        background = colors.accent.withValues(alpha: 0.22);
        foreground = colors.primaryText;
        borderColor = colors.accent.withValues(alpha: 0.35);
      case TicketButtonTone.primary:
      case TicketButtonTone.danger:
        background = filled ? accentColor : Colors.transparent;
        foreground = filled
            ? (tone == TicketButtonTone.primary ? colors.onPrimary : Colors.white)
            : accentColor;
        borderColor = filled ? accentColor : accentColor.withValues(alpha: 0.7);
    }

    final enabled = onPressed != null && !loading;
    final shape = StadiumBorder(side: BorderSide(color: borderColor));

    return Opacity(
      opacity: onPressed == null && !loading ? 0.5 : 1,
      child: Material(
        color: background,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: enabled ? onPressed : null,
          child: Container(
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (loading)
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: foreground,
                    ),
                  )
                else ...[
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(icon, size: 18, color: foreground),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
