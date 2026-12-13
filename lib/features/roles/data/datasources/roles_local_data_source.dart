import 'dart:convert';

import '../../../../core/database/app_database.dart';

class CachedJson {
  const CachedJson(this.data, this.cachedAt);

  final Object data;
  final DateTime cachedAt;
}

/// فوق جدول CacheEntries الموجود (لا تغيير في schema الـ Drift).
class RolesLocalDataSource {
  const RolesLocalDataSource(this._database);

  final AppDatabase _database;

  static const String rolesKey = 'roles.list';
  static const String catalogKey = 'roles.catalog';

  Future<void> save(String key, Object data) {
    return _database.writeEntry(key, jsonEncode(data));
  }

  Future<CachedJson?> read(String key) async {
    final entry = await _database.readEntry(key);
    if (entry == null) {
      return null;
    }
    final decoded = jsonDecode(entry.payload);
    if (decoded == null) {
      return null;
    }
    return CachedJson(decoded as Object, entry.updatedAt);
  }
}
