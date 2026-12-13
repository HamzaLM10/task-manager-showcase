import 'dart:convert';

import '../../../../core/database/app_database.dart';
import '../models/auth_response_models.dart';

class AuthLocalDataSource {
  const AuthLocalDataSource(this._database);

  final AppDatabase _database;

  static const String _profileKey = 'auth.profile';

  Future<void> saveProfile(Map<String, dynamic> json) {
    return _database.writeEntry(_profileKey, jsonEncode(json));
  }

  Future<MeResponseModel?> readProfile() async {
    final json = await _readRaw();
    return json == null ? null : MeResponseModel.fromJson(json);
  }

  /// يحدّث tenant داخل الملف المخزن بعد تجديده من السيرفر.
  Future<void> updateTenant(Map<String, dynamic> tenantJson) async {
    final json = await _readRaw();
    if (json == null) {
      return;
    }
    await saveProfile({...json, 'tenant': tenantJson});
  }

  Future<Map<String, dynamic>?> _readRaw() async {
    final entry = await _database.readEntry(_profileKey);
    if (entry == null) {
      return null;
    }
    final decoded = jsonDecode(entry.payload);
    return decoded is Map<String, dynamic> ? decoded : null;
  }
}