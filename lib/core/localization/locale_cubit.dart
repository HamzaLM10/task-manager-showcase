import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// يدير لغة التطبيق ويحفظها في shared_preferences.
/// الحالة null تعني "لغة الجهاز": MaterialApp يختار حينها من supportedLocales
/// حسب لغة الجهاز (السلوك القديم نفسه).
class LocaleCubit extends Cubit<Locale?> {
  LocaleCubit(this._preferences, {required this.supportedCodes})
      : super(_read(_preferences, supportedCodes));

  static const String _key = 'app_locale';

  final SharedPreferences _preferences;

  /// أكواد اللغات المدعومة (ar و en). قيمة محفوظة خارجها تُعامل كلغة الجهاز.
  final Set<String> supportedCodes;

  static Locale? _read(SharedPreferences preferences, Set<String> supported) {
    final saved = preferences.getString(_key);
    if (saved == null || !supported.contains(saved)) {
      return null;
    }
    return Locale(saved);
  }

  /// languageCode بـ null = اتباع لغة الجهاز.
  Future<void> setLanguage(String? languageCode) async {
    final next = languageCode == null || !supportedCodes.contains(languageCode)
        ? null
        : Locale(languageCode);
    if (next == state) {
      return;
    }
    emit(next);
    if (next == null) {
      await _preferences.remove(_key);
    } else {
      await _preferences.setString(_key, next.languageCode);
    }
  }
}
