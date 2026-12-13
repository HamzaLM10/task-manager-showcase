import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/entities/login_throttle.dart';

/// يخزن حالة القفل في التخزين الآمن (لا SharedPreferences) حتى لا يستطيع
/// تعديلها إلا التطبيق، وتبقى محفوظة بعد إغلاق التطبيق أو إعادة تشغيل الجهاز.
class LoginThrottleLocalDataSource {
  const LoginThrottleLocalDataSource(this._storage);

  final FlutterSecureStorage _storage;

  static const String _keyPrefix = 'auth.login_throttle.';

  Future<LoginThrottle?> read(String identifier) async {
    try {
      final raw = await _storage.read(key: _keyFor(identifier));
      if (raw == null) {
        return null;
      }
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic>
          ? LoginThrottle.fromJson(decoded)
          : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String identifier, LoginThrottle throttle) {
    return _storage.write(
      key: _keyFor(identifier),
      value: jsonEncode(throttle.toJson()),
    );
  }

  Future<void> delete(String identifier) {
    return _storage.delete(key: _keyFor(identifier));
  }

  /// نخزن بصمة SHA-256 بدل المعرّف نفسه حتى لا تظهر رسائل البريد أو أرقام
  /// الهاتف في مفاتيح التخزين.
  String _keyFor(String identifier) {
    final normalized = LoginThrottle.normalizeIdentifier(identifier);
    final digest = sha256.convert(utf8.encode(normalized));
    return '$_keyPrefix$digest';
  }
}
