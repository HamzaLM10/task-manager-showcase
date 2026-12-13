import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// تفضيل "الدخول بالبصمة" على هذا الجهاز.
///
/// لا يحفظ كلمة المرور ولا نسخة منها: البصمة تفتح فقط جلسة محفوظة أصلاً في
/// TokenStorage. لذلك عند الخروج (أو انتهاء الجلسة نهائياً) تُمسح الجلسة
/// ويصبح هذا التفضيل بلا أثر حتى يسجّل المستخدم بكلمة المرور من جديد.
///
/// **الاستثناء الوحيد الذي يبقى بعد الخروج:** إذا عطّل المستخدم البصمة بنفسه
/// من تبويب المزيد (`optOut`) فلا يُعاد تفعيلها تلقائياً بعد الدخول التالي؛
/// تُفعَّل فقط حين يشغّلها بنفسه من جديد (`enable` يمسح هذا الاختيار).
class BiometricLoginStore {
  BiometricLoginStore(this._storage);

  final FlutterSecureStorage _storage;

  static const String _storageKey = 'auth.biometric_login';
  static const String _optOutKey = 'auth.biometric_opt_out';

  bool? _enabled;
  String? _identifier;
  bool _loaded = false;
  bool? _optedOut;

  Future<bool> isEnabled() async {
    await _load();
    return _enabled ?? false;
  }

  /// آخر معرّف (بريد أو هاتف) سجّل به المستخدم، لتعبئة حقل الدخول مسبقاً.
  Future<String?> lastIdentifier() async {
    await _load();
    return _identifier;
  }

  /// هل عطّل المستخدم البصمة صراحةً؟ (يمنع التفعيل التلقائي بعد الدخول.)
  Future<bool> isOptedOut() async {
    if (_optedOut != null) {
      return _optedOut!;
    }
    try {
      _optedOut = await _storage.read(key: _optOutKey) == '1';
    } catch (_) {
      _optedOut = false;
    }
    return _optedOut!;
  }

  /// تفعيل (تلقائي بعد الدخول أو يدوي من المزيد). يمسح اختيار التعطيل الصريح.
  Future<void> enable(String identifier) async {
    _enabled = true;
    _loaded = true;
    final value = identifier.trim();
    if (value.isNotEmpty) {
      _identifier = value;
    }
    await _write();
    if (await isOptedOut()) {
      _optedOut = false;
      await _storage.delete(key: _optOutKey);
    }
  }

  /// تعطيل بقرار المستخدم من المزيد: يمسح التفعيل ويتذكر الرفض حتى لا يُعاد
  /// تفعيل البصمة بصمت بعد الدخول التالي.
  Future<void> optOut() async {
    await disable();
    _optedOut = true;
    await _storage.write(key: _optOutKey, value: '1');
  }

  /// يحدّث المعرّف بعد كل دخول ناجح بكلمة المرور إن كان التفضيل مفعلاً.
  Future<void> rememberIdentifier(String identifier) async {
    await _load();
    if (_enabled != true) {
      return;
    }
    final value = identifier.trim();
    if (value.isEmpty || value == _identifier) {
      return;
    }
    _identifier = value;
    await _write();
  }

  Future<void> disable() async {
    _enabled = false;
    _identifier = null;
    _loaded = true;
    await _storage.delete(key: _storageKey);
  }

  Future<void> _load() async {
    if (_loaded) {
      return;
    }
    try {
      final raw = await _storage.read(key: _storageKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          _enabled = decoded['enabled'] == true;
          _identifier = decoded['identifier'] as String?;
        }
      }
    } catch (_) {
      // تخزين تالف أو غير متاح: نتعامل معه كأن البصمة غير مفعّلة.
      _enabled = false;
      _identifier = null;
    }
    _loaded = true;
  }

  Future<void> _write() {
    return _storage.write(
      key: _storageKey,
      value: jsonEncode({
        'enabled': _enabled ?? false,
        'identifier': _identifier,
      }),
    );
  }
}
