import 'dart:convert';

import '../../../../core/database/app_database.dart';

class CachedSharedDocumentsJson {
  const CachedSharedDocumentsJson(this.rows, this.cachedAt);

  final List<dynamic> rows;
  final DateTime cachedAt;
}

/// فوق جدول CacheEntries الموجود (لا تغيير في schema الـ Drift).
class SharedDocumentsLocalDataSource {
  const SharedDocumentsLocalDataSource(this._database);

  final AppDatabase _database;

  static const String listKey = 'shared_documents.list';

  Future<void> save(List<Map<String, dynamic>> rows) {
    return _database.writeEntry(listKey, jsonEncode(rows));
  }

  Future<CachedSharedDocumentsJson?> read() async {
    final entry = await _database.readEntry(listKey);
    if (entry == null) {
      return null;
    }
    final decoded = jsonDecode(entry.payload);
    if (decoded is! List) {
      return null;
    }
    return CachedSharedDocumentsJson(decoded, entry.updatedAt);
  }
}
