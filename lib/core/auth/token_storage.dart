import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth_tokens.dart';

class TokenStorage {
  TokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const String _storageKey = 'auth_tokens';

  AuthTokens? _cached;
  bool _loaded = false;

  Future<AuthTokens?> read() async {
    if (_loaded) {
      return _cached;
    }
    try {
      final raw = await _storage.read(key: _storageKey);
      if (raw != null) {
        _cached = AuthTokens.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (_) {
      _cached = null;
    }
    _loaded = true;
    return _cached;
  }

  Future<void> save(AuthTokens tokens) async {
    _cached = tokens;
    _loaded = true;
    await _storage.write(key: _storageKey, value: jsonEncode(tokens.toJson()));
  }

  Future<void> clear() async {
    _cached = null;
    _loaded = true;
    await _storage.delete(key: _storageKey);
  }
}