import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import '../localization/locale_cubit.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// خيار لغة واحد. code بـ null = لغة الجهاز.
class _LanguageOption {
  const _LanguageOption({
    required this.code,
    required this.label,
    required this.badge,
  });

  final String? code;
  final String label;

  /// النص داخل الدائرة الصغيرة (ع أو En). null = أيقونة الجهاز.
  final String? badge;
}

List<_LanguageOption> _options(AppLocalizations l10n) => [
      // اسما اللغتين يُكتبان دائماً بلغتهما الأصلية حتى يجدهما أي مستخدم.
      _LanguageOption(code: 'ar', label: l10n.languageArabic, badge: 'ع'),
      _LanguageOption(code: 'en', label: l10n.languageEnglish, badge: 'En'),
      _LanguageOption(code: null, label: l10n.languageSystem, badge: null),
    ];

/// اسم الخيار الحالي (للعرض في صف "اللغة").
String currentLanguageLabel(AppLocalizations l10n, Locale? locale) {
  return switch (locale?.languageCode) {
    'ar' => l10n.languageArabic,
    'en' => l10n.languageEnglish,
    _ => l10n.languageSystem,
  };
}

/// يفتح ورقة اختيار اللغة. الاختيار يغلق الورقة أولاً ثم يغيّر اللغة،
/// حتى لا تُعاد بناء الورقة باتجاه جديد أثناء إغلاقها.
Future<void> showLanguageSheet(BuildContext context) async {
  final cubit = context.read<LocaleCubit>();
  final selected = await showModalBottomSheet<_LanguageChoice>(
    context: context,
    showDragHandle: true,
    backgroundColor: context.colors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
    ),
    builder: (sheetContext) => _LanguageSheet(current: cubit.state),
  );
  if (selected != null) {
    await cubit.setLanguage(selected.code);
  }
}

/// غلاف للنتيجة: لا يمكن إعادة null من الورقة للتعبير عن "لغة الجهاز"
/// لأن null تعني أيضاً "أُغلقت بلا اختيار".
class _LanguageChoice {
  const _LanguageChoice(this.code);

  final String? code;
}

class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet({required this.current});

  final Locale? current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = context.colors;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.screen,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.languageTitle,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.primaryText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.languageSubtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.secondaryText,
              ),
            ),
            const SizedBox(height: 18),
            for (final option in _options(l10n)) ...[
              _LanguageRow(
                option: option,
                selected: option.code == current?.languageCode,
                onTap: () => Navigator.of(context).pop(
                  _LanguageChoice(option.code),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _LanguageOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final badge = option.badge;

    return Material(
      color: selected ? colors.accent.withValues(alpha: 0.14) : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button),
        side: BorderSide(
          color: selected ? colors.accent : colors.border,
          width: selected ? 1.6 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: selected
                      ? LinearGradient(
                          begin: AlignmentDirectional.topStart,
                          end: AlignmentDirectional.bottomEnd,
                          colors: [colors.accent, colors.primary],
                        )
                      : null,
                  color: selected ? null : colors.surfaceElevated,
                ),
                child: badge == null
                    ? Icon(
                        Icons.smartphone_rounded,
                        size: 18,
                        color: selected ? colors.onPrimary : colors.primaryText,
                      )
                    : Text(
                        badge,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color:
                              selected ? colors.onPrimary : colors.primaryText,
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  option.label,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: colors.primaryText,
                  ),
                ),
              ),
              AnimatedScale(
                scale: selected ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 22,
                  color: colors.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// زر صغير أنيق لتبديل اللغة (يُستعمل في شاشة Login).
/// يعرض كود اللغة الحالية المعروضة فعلاً (حتى عند اختيار لغة الجهاز).
class LanguagePillButton extends StatelessWidget {
  const LanguagePillButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    // نراقب الـ cubit حتى يُعاد البناء عند التغيير، والنص من اللغة الفعلية.
    context.watch<LocaleCubit>();
    final code = Localizations.localeOf(context).languageCode;

    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.languageTitle,
      child: Material(
        color: colors.surface.withValues(alpha: 0.85),
        shape: StadiumBorder(side: BorderSide(color: colors.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showLanguageSheet(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.translate_rounded, size: 16, color: colors.primary),
                const SizedBox(width: 6),
                Text(
                  code == 'ar' ? 'ع' : 'EN',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primaryText,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: colors.secondaryText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
