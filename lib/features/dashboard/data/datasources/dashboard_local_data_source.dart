import 'dart:convert';

import '../../../../core/database/app_database.dart';

class CachedJson<T> {
  const CachedJson(this.value, this.cachedAt);

  final T value;
  final DateTime cachedAt;
}

class DashboardLocalDataSource {
  const DashboardLocalDataSource(this._database);

  final AppDatabase _database;

  static const String _statisticsKey = 'dashboard.statistics';
  static const String _tasksKey = 'dashboard.upcoming_tasks';
  static const String _unreadKey = 'dashboard.unread_count';

  Future<void> saveStatistics(Map<String, dynamic> json) {
    return _database.writeEntry(_statisticsKey, jsonEncode(json));
  }

  Future<void> saveUpcomingTasks(List<Map<String, dynamic>> json) {
    return _database.writeEntry(_tasksKey, jsonEncode(json));
  }

  Future<void> saveUnreadCount(int count) {
    return _database.writeEntry(_unreadKey, count.toString());
  }

  Future<CachedJson<Map<String, dynamic>>?> readStatistics() async {
    final entry = await _database.readEntry(_statisticsKey);
    if (entry == null) {
      return null;
    }
    final decoded = jsonDecode(entry.payload);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }
    return CachedJson(decoded, entry.updatedAt);
  }

  Future<List<Map<String, dynamic>>> readUpcomingTasks() async {
    final entry = await _database.readEntry(_tasksKey);
    if (entry == null) {
      return const [];
    }
    final decoded = jsonDecode(entry.payload);
    if (decoded is! List) {
      return const [];
    }
    return decoded.whereType<Map<String, dynamic>>().toList();
  }

  Future<int?> readUnreadCount() async {
    final entry = await _database.readEntry(_unreadKey);
    return entry == null ? null : int.tryParse(entry.payload);
  }
}