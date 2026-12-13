import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// شريحة اختيار (تصنيف، حالة، ترتيب...) تُستعمل في الصفحة وورقة الفلتر
/// والنموذج. Material + InkWell بلا ChoiceChip.
class ArchivePill extends StatelessWidget {
  const ArchivePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected
          ? colors.primary
          : colors.surfaceElevated.withValues(alpha: 0.5),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: selected ? colors.onPrimary : colors.primary,
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: selected ? colors.onPrimary : colors.primaryText,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
