import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._preferences) : super(_read(_preferences));

  static const String _key = 'theme_mode';

  final SharedPreferences _preferences;

  static ThemeMode _read(SharedPreferences preferences) {
    final saved = preferences.getString(_key);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == state) {
      return;
    }
    emit(mode);
    await _preferences.setString(_key, mode.name);
  }
}