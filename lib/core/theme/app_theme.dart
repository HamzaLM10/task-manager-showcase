import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_dimens.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(AppColorTokens.light, Brightness.light);

  static ThemeData get dark => _build(AppColorTokens.dark, Brightness.dark);

  static ThemeData _build(AppColorTokens t, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: t.primary,
      onPrimary: t.onPrimary,
      secondary: t.accent,
      onSecondary: t.onAccent,
      error: t.danger,
      onError: Colors.white,
      surface: t.surface,
      onSurface: t.primaryText,
      onSurfaceVariant: t.secondaryText,
      outline: t.border,
      outlineVariant: t.divider,
      surfaceContainerHighest: t.surfaceElevated,
    );

    final baseText =
        ThemeData(brightness: brightness, useMaterial3: true).textTheme;
    final colored = baseText.apply(
      bodyColor: t.primaryText,
      displayColor: t.primaryText,
    );
    final textTheme = colored.copyWith(
      titleLarge: colored.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: colored.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      labelSmall: colored.labelSmall?.copyWith(color: t.secondaryText),
    );

    const buttonText = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: t.background,
      canvasColor: t.backgroundSecondary,
      textTheme: textTheme,
      extensions: [t],
      iconTheme: IconThemeData(color: t.primaryText),
      dividerTheme: DividerThemeData(color: t.divider, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: t.background,
        foregroundColor: t.primaryText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: t.backgroundSecondary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: t.accent.withValues(alpha: 0.28),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? t.primary : t.secondaryText);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? t.primary : t.secondaryText,
          );
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: t.primary,
          foregroundColor: t.onPrimary,
          disabledBackgroundColor: t.surfaceElevated,
          disabledForegroundColor: t.secondaryText,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          textStyle: buttonText,
          shape: _shape(AppRadius.button),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: t.primary,
          foregroundColor: t.onPrimary,
          disabledBackgroundColor: t.surfaceElevated,
          disabledForegroundColor: t.secondaryText,
          minimumSize: const Size.fromHeight(52),
          textStyle: buttonText,
          shape: _shape(AppRadius.button),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: t.primary,
          disabledForegroundColor: t.secondaryText,
          side: BorderSide(color: t.primary),
          minimumSize: const Size(64, 52),
          textStyle: buttonText,
          shape: _shape(AppRadius.button),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: t.primary,
          disabledForegroundColor: t.secondaryText,
          textStyle: buttonText,
          shape: _shape(AppRadius.button),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: t.primary,
        foregroundColor: t.onPrimary,
        elevation: 2,
        shape: const CircleBorder(),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? t.primary
                : Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? t.onPrimary
                : t.primaryText;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: t.border)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.inputBackground,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: TextStyle(color: t.placeholder),
        labelStyle: TextStyle(color: t.secondaryText),
        floatingLabelStyle: TextStyle(color: t.primary),
        errorStyle: TextStyle(color: t.danger),
        prefixIconColor: t.secondaryText,
        suffixIconColor: t.secondaryText,
        border: _outline(t.inputBorder),
        enabledBorder: _outline(t.inputBorder),
        focusedBorder: _outline(t.primary, width: 1.6),
        errorBorder: _outline(t.danger),
        focusedErrorBorder: _outline(t.danger, width: 1.6),
        disabledBorder: _outline(t.divider),
      ),
      cardTheme: CardThemeData(
        color: t.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: t.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        shape: _shape(AppRadius.card + 2),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle:
            textTheme.bodyMedium?.copyWith(color: t.secondaryText),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.surface,
        modalBackgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: t.border,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: t.surface,
        surfaceTintColor: Colors.transparent,
        shape: _shape(AppRadius.input),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? t.primary
              : Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(t.onPrimary),
        side: BorderSide(color: t.secondaryText, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? t.primary
              : t.secondaryText;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? t.onPrimary
              : t.secondaryText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? t.primary
              : t.surfaceElevated;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? Colors.transparent
              : t.border;
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: t.primaryText,
        unselectedLabelColor: t.secondaryText,
        indicatorColor: t.accent,
        dividerColor: t.divider,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: t.surface,
        selectedColor: t.surfaceElevated,
        checkmarkColor: t.primary,
        labelStyle: TextStyle(color: t.primaryText),
        side: BorderSide(color: t.border),
        shape: _shape(AppRadius.small),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: t.primary,
        linearTrackColor: t.surfaceElevated,
        circularTrackColor: t.surfaceElevated,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: t.surfaceElevated,
        contentTextStyle: textTheme.bodyMedium,
        actionTextColor: t.primary,
        behavior: SnackBarBehavior.floating,
        shape: _shape(AppRadius.button),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: t.primaryText,
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        textStyle: TextStyle(color: t.background),
      ),
    );
  }
}

RoundedRectangleBorder _shape(double radius) {
  return RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
}

OutlineInputBorder _outline(Color color, {double width = 1}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.input),
    borderSide: BorderSide(color: color, width: width),
  );
}