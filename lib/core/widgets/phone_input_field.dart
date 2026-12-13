import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../phone/country_dial_codes.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// حقل هاتف برمز دولة قابل للاختيار داخل الحقل نفسه.
///
/// - الافتراضي رمز السعودية (يمرّره الأب عبر [country]).
/// - المستخدم يضغط على الرمز ليختار دولة من قائمة قابلة للبحث،
///   أو يكتب الرقم دولياً كاملاً (يبدأ بـ + أو 00) فيُتعرَّف على الدولة تلقائياً.
/// - الأب يحسب الرقم النهائي بـ [composePhone] ويتحقق بـ [isValidPhone].
class PhoneInputField extends StatelessWidget {
  const PhoneInputField({
    super.key,
    required this.controller,
    required this.country,
    required this.onCountryChanged,
    this.enabled = true,
    this.label,
  });

  final TextEditingController controller;
  final CountryDialCode country;
  final ValueChanged<CountryDialCode> onCountryChanged;
  final bool enabled;
  final String? label;

  void _onTextChanged(String value) {
    final text = value.replaceAll(RegExp(r'[\s\-()]'), '');
    if (text.startsWith('+') || text.startsWith('00')) {
      final match = matchCountryByNumber(text);
      if (match != null && match.dialCode != country.dialCode) {
        onCountryChanged(match);
      }
    }
  }

  Future<void> _pick(BuildContext context) async {
    final picked = await showCountryPickerSheet(context, selected: country);
    if (picked != null) {
      onCountryChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.phone,
      textDirection: TextDirection.ltr,
      autofillHints: const [AutofillHints.telephoneNumber],
      onChanged: _onTextChanged,
      decoration: InputDecoration(
        labelText: label ?? l10n.phoneNumber,
        hintText: '5XXXXXXXX',
        prefixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(start: 6, end: 2),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.small),
              onTap: enabled ? () => _pick(context) : null,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CountryFlag(country, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        country.plusCode,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colors.primaryText,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Icon(
                        Icons.arrow_drop_down_rounded,
                        color: colors.secondaryText,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minHeight: 48),
        helperText: l10n.phoneFieldHelper,
        helperMaxLines: 2,
      ),
    );
  }
}

/// ورقة اختيار الدولة: بحث بالاسم أو الرمز، والدولة الحالية معلّمة.
Future<CountryDialCode?> showCountryPickerSheet(
  BuildContext context, {
  required CountryDialCode selected,
}) {
  return showModalBottomSheet<CountryDialCode>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.colors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (_) => _CountryPickerBody(selected: selected),
  );
}

class _CountryPickerBody extends StatefulWidget {
  const _CountryPickerBody({required this.selected});

  final CountryDialCode selected;

  @override
  State<_CountryPickerBody> createState() => _CountryPickerBodyState();
}

class _CountryPickerBodyState extends State<_CountryPickerBody> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final lang = Localizations.localeOf(context).languageCode;
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final height = MediaQuery.sizeOf(context).height;

    final items = [
      for (final c in countryDialCodes)
        if (c.matches(_query, lang)) c,
    ];

    return SizedBox(
      height: height * 0.8,
      child: Padding(
        padding: EdgeInsets.only(bottom: insets),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
              ),
              child: TextField(
                autofocus: false,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: l10n.countrySearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        l10n.countryNoResults,
                        style: TextStyle(color: colors.secondaryText),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screen,
                        vertical: 4,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final country = items[index];
                        final isSelected = country == widget.selected;
                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(AppRadius.small),
                            onTap: () => Navigator.of(context).pop(country),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  CountryFlag(country, size: 22),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      country.name(lang),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            color: colors.primaryText,
                                            fontWeight: isSelected
                                                ? FontWeight.w800
                                                : FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      country.plusCode,
                                      style: TextStyle(
                                        color: colors.secondaryText,
                                      ),
                                    ),
                                  ),
                                  if (isSelected) ...[
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: colors.accent,
                                      size: 20,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// علم الدولة. الإيموجي يعتمد على خط الجهاز، وبعض الأجهزة ما زالت تعرض علم
/// سوريا القديم، فنرسم علم سوريا الحالي (الأخضر) يدوياً ونترك بقية الدول
/// للإيموجي.
class CountryFlag extends StatelessWidget {
  const CountryFlag(this.country, {super.key, this.size = 20});

  final CountryDialCode country;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (country.iso != 'SY') {
      return Text(country.flag, style: TextStyle(fontSize: size));
    }
    return SizedBox(
      width: size * 1.3,
      height: size * 0.9,
      child: const CustomPaint(painter: _SyriaFlagPainter()),
    );
  }
}

class _SyriaFlagPainter extends CustomPainter {
  const _SyriaFlagPainter();

  // ألوان العلم الرسمية، وهي استثناء مقصود لقاعدة عدم كتابة HEX في الشاشات.
  static const _green = Color(0xFF007A3D);
  static const _white = Color(0xFFFFFFFF);
  static const _black = Color(0xFF000000);
  static const _red = Color(0xFFCE1126);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(rect, const Radius.circular(2.5)));

    final band = size.height / 3;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, band), Paint()..color = _green);
    canvas.drawRect(
      Rect.fromLTWH(0, band, size.width, band),
      Paint()..color = _white,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, band * 2, size.width, band),
      Paint()..color = _black,
    );

    final starPaint = Paint()..color = _red;
    final radius = band * 0.4;
    final cy = size.height / 2;
    for (final fraction in const [0.28, 0.5, 0.72]) {
      canvas.drawPath(_star(Offset(size.width * fraction, cy), radius), starPaint);
    }
    canvas.restore();
  }

  Path _star(Offset center, double outer) {
    final inner = outer * 0.382;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? outer : inner;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
