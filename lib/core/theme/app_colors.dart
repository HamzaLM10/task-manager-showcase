import 'package:flutter/material.dart';

const Color _success = Color(0xFF4F9B68);
const Color _warning = Color(0xFFE6A044);
const Color _danger = Color(0xFFD95C4F);
const Color _info = Color(0xFF7195B5);

@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  const AppColorTokens({
    required this.background,
    required this.backgroundSecondary,
    required this.surface,
    required this.surfaceElevated,
    required this.primary,
    required this.onPrimary,
    required this.primaryText,
    required this.secondaryText,
    required this.accent,
    required this.onAccent,
    required this.border,
    required this.divider,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.inputBackground,
    required this.inputBorder,
    required this.placeholder,
  });

  final Color background;
  final Color backgroundSecondary;
  final Color surface;
  final Color surfaceElevated;
  final Color primary;
  final Color onPrimary;
  final Color primaryText;
  final Color secondaryText;
  final Color accent;
  final Color onAccent;
  final Color border;
  final Color divider;
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;
  final Color inputBackground;
  final Color inputBorder;
  final Color placeholder;

  static const AppColorTokens light = AppColorTokens(
    background: Color(0xFFF7EFE3),
    backgroundSecondary: Color(0xFFEFE1CF),
    surface: Color(0xFFEFE1CF),
    surfaceElevated: Color(0xFFD8BEA0),
    primary: Color(0xFF795438),
    onPrimary: Color(0xFFF7EFE3),
    primaryText: Color(0xFF4A2E1F),
    secondaryText: Color(0xFF6F5B4B),
    accent: Color(0xFFD6A15D),
    onAccent: Color(0xFF4A2E1F),
    border: Color(0xFFD8BEA0),
    divider: Color(0xFFD8BEA0),
    success: _success,
    warning: _warning,
    danger: _danger,
    info: _info,
    inputBackground: Color(0xFFEFE1CF),
    inputBorder: Color(0xFFD8BEA0),
    placeholder: Color(0xFF8C7A6A),
  );

  static const AppColorTokens dark = AppColorTokens(
    background: Color(0xFF1B100B),
    backgroundSecondary: Color(0xFF291910),
    surface: Color(0xFF39251A),
    surfaceElevated: Color(0xFF593B29),
    primary: Color(0xFFD6A15D),
    onPrimary: Color(0xFF1B100B),
    primaryText: Color(0xFFF5E8D5),
    secondaryText: Color(0xFFC2B3A2),
    accent: Color(0xFFD6A15D),
    onAccent: Color(0xFF1B100B),
    border: Color(0xFF593B29),
    divider: Color(0xFF39251A),
    success: _success,
    warning: _warning,
    danger: _danger,
    info: _info,
    inputBackground: Color(0xFF39251A),
    inputBorder: Color(0xFF593B29),
    placeholder: Color(0xFFA99A8A),
  );

  @override
  AppColorTokens copyWith({
    Color? background,
    Color? backgroundSecondary,
    Color? surface,
    Color? surfaceElevated,
    Color? primary,
    Color? onPrimary,
    Color? primaryText,
    Color? secondaryText,
    Color? accent,
    Color? onAccent,
    Color? border,
    Color? divider,
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
    Color? inputBackground,
    Color? inputBorder,
    Color? placeholder,
  }) {
    return AppColorTokens(
      background: background ?? this.background,
      backgroundSecondary: backgroundSecondary ?? this.backgroundSecondary,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryText: primaryText ?? this.primaryText,
      secondaryText: secondaryText ?? this.secondaryText,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
      inputBackground: inputBackground ?? this.inputBackground,
      inputBorder: inputBorder ?? this.inputBorder,
      placeholder: placeholder ?? this.placeholder,
    );
  }

  @override
  AppColorTokens lerp(ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) {
      return this;
    }
    return AppColorTokens(
      background: Color.lerp(background, other.background, t)!,
      backgroundSecondary:
          Color.lerp(backgroundSecondary, other.backgroundSecondary, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      info: Color.lerp(info, other.info, t)!,
      inputBackground: Color.lerp(inputBackground, other.inputBackground, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      placeholder: Color.lerp(placeholder, other.placeholder, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColorTokens get colors => Theme.of(this).extension<AppColorTokens>()!;
}