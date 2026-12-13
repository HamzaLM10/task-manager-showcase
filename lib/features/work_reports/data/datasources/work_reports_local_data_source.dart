import 'dart:convert';

import '../../../../core/database/app_database.dart';

class CachedWorkReportsJson {
  const CachedWorkReportsJson(this.rows, this.cachedAt);

  final List<dynamic> rows;
  final DateTime cachedAt;
}

/// فوق جدول CacheEntries الموجود (لا تغيير في schema الـ Drift).
class WorkReportsLocalDataSource {
  const WorkReportsLocalDataSource(this._database);

  final AppDatabase _database;

  static const String listKey = 'work_reports.list';

  Future<void> save(List<Map<String, dynamic>> rows) {
    return _database.writeEntry(listKey, jsonEncode(rows));
  }

  Future<CachedWorkReportsJson?> read() async {
    final entry = await _database.readEntry(listKey);
    if (entry == null) {
      return null;
    }
    final decoded = jsonDecode(entry.payload);
    if (decoded is! List) {
      return null;
    }
    return CachedWorkReportsJson(decoded, entry.updatedAt);
  }
}
