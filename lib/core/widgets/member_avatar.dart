import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// صورة العضو (أو أول حرف من اسمه) مع حلقة ذهبية، ونقطة حالة اختيارية:
/// خضراء للنشط ورمادية لغير النشط. [isActive] = null يخفي النقطة.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    super.key,
    required this.name,
    this.url,
    this.size = 56,
    this.isActive,
  });

  final String name;
  final String? url;
  final double size;
  final bool? isActive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final active = isActive;

    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: colors.surfaceElevated,
      child: Text(
        _initial(name),
        style: textTheme.titleMedium?.copyWith(
          color: colors.primaryText,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    final imageUrl = url;
    final image = imageUrl == null || imageUrl.isEmpty
        ? fallback
        : Image.network(
            imageUrl,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => fallback,
            loadingBuilder: (context, child, progress) {
              return progress == null ? child : fallback;
            },
          );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: colors.accent.withValues(alpha: 0.7),
              width: 1.5,
            ),
          ),
          child: ClipOval(child: image),
        ),
        if (active != null)
          PositionedDirectional(
            end: 0,
            bottom: 2,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: active ? colors.success : colors.placeholder,
                shape: BoxShape.circle,
                border: Border.all(color: colors.surface, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  static String _initial(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) {
      return '?';
    }
    return String.fromCharCode(trimmed.runes.first).toUpperCase();
  }
}
