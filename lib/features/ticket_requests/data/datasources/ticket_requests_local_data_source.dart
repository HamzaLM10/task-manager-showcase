import 'dart:convert';

import '../../../../core/database/app_database.dart';

class TicketCachedRows {
  const TicketCachedRows(this.rows, this.cachedAt);

  final List<Map<String, dynamic>> rows;
  final DateTime cachedAt;
}

/// فوق جدول CacheEntries الموجود (لا تغيير في schema الـ Drift). يخزّن JSON
/// الطلبات الخام للقائمة الكاملة (بلا بحث ولا فلتر) بالمفتاح
/// `ticket_requests.list`.
class TicketRequestsLocalDataSource {
  const TicketRequestsLocalDataSource(this._database);

  final AppDatabase _database;

  static const String listKey = 'ticket_requests.list';

  Future<void> saveRows(List<Map<String, dynamic>> rows) {
    return _database.writeEntry(listKey, jsonEncode(rows));
  }

  Future<TicketCachedRows?> readRows() async {
    final entry = await _database.readEntry(listKey);
    if (entry == null) {
      return null;
    }
    final decoded = jsonDecode(entry.payload);
    if (decoded is! List) {
      return null;
    }
    return TicketCachedRows(
      decoded.whereType<Map<String, dynamic>>().toList(),
      entry.updatedAt,
    );
  }
}
