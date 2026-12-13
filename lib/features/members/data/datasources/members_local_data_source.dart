import 'dart:convert';

import '../../../../core/database/app_database.dart';

class CachedRows {
  const CachedRows(this.rows, this.cachedAt);

  final List<Map<String, dynamic>> rows;
  final DateTime cachedAt;
}

/// يستخدم جدول CacheEntries الموجود (مفتاح + JSON)، فلا حاجة لتغيير
/// schema الـ Drift ولا لإعادة توليد app_database.g.dart.
class MembersLocalDataSource {
  const MembersLocalDataSource(this._database);

  final AppDatabase _database;

  static const String usersKey = 'members.users';
  static const String positionsKey = 'members.positions';
  static const String invitationsKey = 'members.invitations';

  Future<void> save(String key, List<Map<String, dynamic>> rows) {
    return _database.writeEntry(key, jsonEncode(rows));
  }

  Future<CachedRows?> read(String key) async {
    final entry = await _database.readEntry(key);
    if (entry == null) {
      return null;
    }
    final decoded = jsonDecode(entry.payload);
    if (decoded is! List) {
      return null;
    }
    return CachedRows(
      decoded.whereType<Map<String, dynamic>>().toList(),
      entry.updatedAt,
    );
  }
}
