import 'dart:convert';

import '../../../../core/database/app_database.dart';

class CachedArchiveJson {
  const CachedArchiveJson(this.rows, this.cachedAt);

  final List<dynamic> rows;
  final DateTime cachedAt;
}

/// فوق جدول CacheEntries الموجود (لا تغيير في schema الـ Drift).
class ArchiveLocalDataSource {
  const ArchiveLocalDataSource(this._database);

  final AppDatabase _database;

  static const String documentsKey = 'archive.documents';
  static const String categoriesKey = 'archive.categories';

  Future<void> saveDocuments(List<Map<String, dynamic>> rows) {
    return _database.writeEntry(documentsKey, jsonEncode(rows));
  }

  Future<CachedArchiveJson?> readDocuments() => _read(documentsKey);

  Future<void> saveCategories(List<Map<String, dynamic>> rows) {
    return _database.writeEntry(categoriesKey, jsonEncode(rows));
  }

  Future<CachedArchiveJson?> readCategories() => _read(categoriesKey);

  Future<CachedArchiveJson?> _read(String key) async {
    final entry = await _database.readEntry(key);
    if (entry == null) {
      return null;
    }
    final decoded = jsonDecode(entry.payload);
    if (decoded is! List) {
      return null;
    }
    return CachedArchiveJson(decoded, entry.updatedAt);
  }
}
