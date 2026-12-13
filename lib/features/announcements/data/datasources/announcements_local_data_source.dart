import 'dart:convert';

import '../../../../core/database/app_database.dart';

class CachedAnnouncementsJson {
  const CachedAnnouncementsJson(this.rows, this.cachedAt);

  final List<dynamic> rows;
  final DateTime cachedAt;
}

/// فوق جدول CacheEntries الموجود (لا تغيير في schema الـ Drift).
class AnnouncementsLocalDataSource {
  const AnnouncementsLocalDataSource(this._database);

  final AppDatabase _database;

  static const String listKey = 'announcements.list';

  Future<void> save(List<Map<String, dynamic>> rows) {
    return _database.writeEntry(listKey, jsonEncode(rows));
  }

  Future<CachedAnnouncementsJson?> read() async {
    final entry = await _database.readEntry(listKey);
    if (entry == null) {
      return null;
    }
    final decoded = jsonDecode(entry.payload);
    if (decoded is! List) {
      return null;
    }
    return CachedAnnouncementsJson(decoded, entry.updatedAt);
  }
}
