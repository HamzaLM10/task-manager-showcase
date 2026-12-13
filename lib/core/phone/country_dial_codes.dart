import 'package:flutter/widgets.dart';

/// دولة برمز اتصالها الدولي. القائمة مرتبة: السعودية ثم الخليج والعرب ثم البقية.
@immutable
class CountryDialCode {
  const CountryDialCode(this.iso, this.dialCode, this.nameEn, this.nameAr);

  /// رمز ISO 3166-1 من حرفين (مثل SA).
  final String iso;

  /// رمز الاتصال بلا علامة + (مثل 966).
  final String dialCode;
  final String nameEn;
  final String nameAr;

  String get plusCode => '+$dialCode';

  /// علم الدولة كحروف Unicode (regional indicators).
  String get flag => String.fromCharCodes(
        iso.codeUnits.map((unit) => 0x1F1E6 + unit - 0x41),
      );

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  bool matches(String query, String languageCode) {
    final q = query.trim().toLowerCase().replaceAll('+', '');
    if (q.isEmpty) {
      return true;
    }
    return nameEn.toLowerCase().contains(q) ||
        nameAr.contains(q) ||
        dialCode.startsWith(q) ||
        iso.toLowerCase() == q;
  }

  @override
  bool operator ==(Object other) =>
      other is CountryDialCode && other.iso == iso;

  @override
  int get hashCode => iso.hashCode;
}

/// الافتراضي: السعودية.
const CountryDialCode defaultCountry = CountryDialCode(
  'SA',
  '966',
  'Saudi Arabia',
  'السعودية',
);

const List<CountryDialCode> countryDialCodes = [
  CountryDialCode('SA', '966', 'Saudi Arabia', 'السعودية'),
  CountryDialCode('AE', '971', 'United Arab Emirates', 'الإمارات'),
  CountryDialCode('KW', '965', 'Kuwait', 'الكويت'),
  CountryDialCode('QA', '974', 'Qatar', 'قطر'),
  CountryDialCode('BH', '973', 'Bahrain', 'البحرين'),
  CountryDialCode('OM', '968', 'Oman', 'عُمان'),
  CountryDialCode('YE', '967', 'Yemen', 'اليمن'),
  CountryDialCode('IQ', '964', 'Iraq', 'العراق'),
  CountryDialCode('SY', '963', 'Syria', 'سوريا'),
  CountryDialCode('JO', '962', 'Jordan', 'الأردن'),
  CountryDialCode('LB', '961', 'Lebanon', 'لبنان'),
  CountryDialCode('PS', '970', 'Palestine', 'فلسطين'),
  CountryDialCode('EG', '20', 'Egypt', 'مصر'),
  CountryDialCode('SD', '249', 'Sudan', 'السودان'),
  CountryDialCode('LY', '218', 'Libya', 'ليبيا'),
  CountryDialCode('TN', '216', 'Tunisia', 'تونس'),
  CountryDialCode('DZ', '213', 'Algeria', 'الجزائر'),
  CountryDialCode('MA', '212', 'Morocco', 'المغرب'),
  CountryDialCode('MR', '222', 'Mauritania', 'موريتانيا'),
  CountryDialCode('SO', '252', 'Somalia', 'الصومال'),
  CountryDialCode('DJ', '253', 'Djibouti', 'جيبوتي'),
  CountryDialCode('KM', '269', 'Comoros', 'جزر القمر'),
  CountryDialCode('TR', '90', 'Türkiye', 'تركيا'),
  CountryDialCode('IR', '98', 'Iran', 'إيران'),
  CountryDialCode('PK', '92', 'Pakistan', 'باكستان'),
  CountryDialCode('IN', '91', 'India', 'الهند'),
  CountryDialCode('BD', '880', 'Bangladesh', 'بنغلاديش'),
  CountryDialCode('LK', '94', 'Sri Lanka', 'سريلانكا'),
  CountryDialCode('NP', '977', 'Nepal', 'نيبال'),
  CountryDialCode('AF', '93', 'Afghanistan', 'أفغانستان'),
  CountryDialCode('PH', '63', 'Philippines', 'الفلبين'),
  CountryDialCode('ID', '62', 'Indonesia', 'إندونيسيا'),
  CountryDialCode('MY', '60', 'Malaysia', 'ماليزيا'),
  CountryDialCode('SG', '65', 'Singapore', 'سنغافورة'),
  CountryDialCode('TH', '66', 'Thailand', 'تايلاند'),
  CountryDialCode('VN', '84', 'Vietnam', 'فيتنام'),
  CountryDialCode('CN', '86', 'China', 'الصين'),
  CountryDialCode('JP', '81', 'Japan', 'اليابان'),
  CountryDialCode('KR', '82', 'South Korea', 'كوريا الجنوبية'),
  CountryDialCode('AU', '61', 'Australia', 'أستراليا'),
  CountryDialCode('NZ', '64', 'New Zealand', 'نيوزيلندا'),
  CountryDialCode('US', '1', 'United States', 'الولايات المتحدة'),
  CountryDialCode('CA', '1', 'Canada', 'كندا'),
  CountryDialCode('MX', '52', 'Mexico', 'المكسيك'),
  CountryDialCode('BR', '55', 'Brazil', 'البرازيل'),
  CountryDialCode('AR', '54', 'Argentina', 'الأرجنتين'),
  CountryDialCode('GB', '44', 'United Kingdom', 'المملكة المتحدة'),
  CountryDialCode('IE', '353', 'Ireland', 'أيرلندا'),
  CountryDialCode('FR', '33', 'France', 'فرنسا'),
  CountryDialCode('DE', '49', 'Germany', 'ألمانيا'),
  CountryDialCode('IT', '39', 'Italy', 'إيطاليا'),
  CountryDialCode('ES', '34', 'Spain', 'إسبانيا'),
  CountryDialCode('PT', '351', 'Portugal', 'البرتغال'),
  CountryDialCode('NL', '31', 'Netherlands', 'هولندا'),
  CountryDialCode('BE', '32', 'Belgium', 'بلجيكا'),
  CountryDialCode('CH', '41', 'Switzerland', 'سويسرا'),
  CountryDialCode('AT', '43', 'Austria', 'النمسا'),
  CountryDialCode('SE', '46', 'Sweden', 'السويد'),
  CountryDialCode('NO', '47', 'Norway', 'النرويج'),
  CountryDialCode('DK', '45', 'Denmark', 'الدنمارك'),
  CountryDialCode('FI', '358', 'Finland', 'فنلندا'),
  CountryDialCode('GR', '30', 'Greece', 'اليونان'),
  CountryDialCode('PL', '48', 'Poland', 'بولندا'),
  CountryDialCode('RO', '40', 'Romania', 'رومانيا'),
  CountryDialCode('UA', '380', 'Ukraine', 'أوكرانيا'),
  CountryDialCode('RU', '7', 'Russia', 'روسيا'),
  CountryDialCode('KZ', '7', 'Kazakhstan', 'كازاخستان'),
  CountryDialCode('AZ', '994', 'Azerbaijan', 'أذربيجان'),
  CountryDialCode('ET', '251', 'Ethiopia', 'إثيوبيا'),
  CountryDialCode('ER', '291', 'Eritrea', 'إريتريا'),
  CountryDialCode('KE', '254', 'Kenya', 'كينيا'),
  CountryDialCode('NG', '234', 'Nigeria', 'نيجيريا'),
  CountryDialCode('GH', '233', 'Ghana', 'غانا'),
  CountryDialCode('ZA', '27', 'South Africa', 'جنوب أفريقيا'),
  CountryDialCode('SN', '221', 'Senegal', 'السنغال'),
  CountryDialCode('CM', '237', 'Cameroon', 'الكاميرون'),
  CountryDialCode('CY', '357', 'Cyprus', 'قبرص'),
];

/// أطول رمز اتصال يطابق بداية رقم دولي مكتوب بـ + (أو null).
CountryDialCode? matchCountryByNumber(String international) {
  final digits = international.replaceAll(RegExp(r'[^0-9]'), '');
  CountryDialCode? best;
  for (final country in countryDialCodes) {
    if (digits.startsWith(country.dialCode) &&
        (best == null || country.dialCode.length > best.dialCode.length)) {
      best = country;
    }
  }
  return best;
}

/// يبني الرقم النهائي بصيغة E.164 المبسّطة (+ والأرقام فقط):
/// - يبدأ بـ + أو 00: يُعتبر دولياً كاملاً ولا يُضاف له رمز.
/// - غير ذلك: يُحذف الصفر الأول المحلي ويُضاف [country].
String composePhone(String input, CountryDialCode country) {
  final cleaned = input.replaceAll(RegExp(r'[\s\-()]'), '');
  if (cleaned.startsWith('+')) {
    return cleaned;
  }
  if (cleaned.startsWith('00')) {
    return '+${cleaned.substring(2)}';
  }
  final local = cleaned.replaceFirst(RegExp(r'^0+'), '');
  return '+${country.dialCode}$local';
}

/// الرقم النهائي صالح: + ثم 8 إلى 15 رقماً.
bool isValidPhone(String composed) =>
    RegExp(r'^\+[0-9]{8,15}$').hasMatch(composed);
