import 'dart:convert';

import '../../../../core/database/app_database.dart';

class CachedNotificationsJson {
  const CachedNotificationsJson(this.items, this.cachedAt);

  final List<Map<String, dynamic>> items;
  final DateTime cachedAt;
}

/// كاش الصفحة الأولى من الإشعارات في CacheEntries (JSON خام يُقرأ بنفس
/// parseNotification). يُمسح مع بقية الكاش عند الخروج (clearAll).
class NotificationsLocalDataSource {
  const NotificationsLocalDataSource(this._database);

  final AppDatabase _database;

  static const String _key = 'notifications.list';

  Future<void> save(List<Map<String, dynamic>> items) {
    return _database.writeEntry(_key, jsonEncode(items));
  }

  Future<CachedNotificationsJson?> read() async {
    final entry = await _database.readEntry(_key);
    if (entry == null) {
      return null;
    }
    final decoded = jsonDecode(entry.payload);
    if (decoded is! List) {
      return null;
    }
    return CachedNotificationsJson(
      decoded.whereType<Map<String, dynamic>>().toList(),
      entry.updatedAt,
    );
  }

  /// يعلّم إشعاراً (أو كلها إن كان [id] null) كمقروء داخل الكاش، فلا يظهر
  /// غير مقروء عند فتح الصفحة دون اتصال.
  Future<void> markRead(String? id) async {
    final cached = await read();
    if (cached == null) {
      return;
    }
    final now = DateTime.now().toUtc().toIso8601String();
    final updated = [
      for (final item in cached.items)
        if ((id == null || item['id']?.toString() == id) &&
            item['read_at'] == null)
          {...item, 'read_at': now}
        else
          item,
    ];
    await save(updated);
  }
}
