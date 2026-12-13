import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../projects/data/mappers/projects_mappers.dart';

/// كاش المهام المستقلة في جدول Drift (TaskRows). الأعمدة للبحث والفلترة،
/// و payload يحفظ JSON الكامل.
class TasksLocalDataSource {
  const TasksLocalDataSource(this._database);

  final AppDatabase _database;

  /// يستبدل المحفوظ بالقائمة الكاملة الجديدة، محافظاً على ترتيب السيرفر.
  Future<void> saveAll(List<Map<String, dynamic>> tasks) {
    final now = DateTime.now();
    final rows = <TaskRowsCompanion>[];
    for (var index = 0; index < tasks.length; index++) {
      final json = tasks[index];
      final id = json['id'];
      if (id is! int) {
        continue;
      }
      rows.add(
        TaskRowsCompanion(
          id: Value(id),
          position: Value(index),
          title: Value(json['title'] as String? ?? ''),
          description: Value(json['description'] as String?),
          priority: Value(json['priority'] as String? ?? ''),
          status: Value(json['status'] as String? ?? ''),
          startDate: Value(parseApiDate(json['start_date'])),
          endDate: Value(parseApiDate(json['end_date'])),
          payload: Value(jsonEncode(json)),
          cachedAt: Value(now),
        ),
      );
    }
    return _database.replaceTasks(rows);
  }

  /// يقرأ المهام المحفوظة. بلا معاملات يعيد الكل. التاريخ يُفلتر في
  /// TaskFilter حتى تكون دلالته واحدة متصلاً وغير متصل.
  Future<List<Map<String, dynamic>>> read({
    String? search,
    String? status,
    String? priority,
  }) async {
    final rows = await _database.queryTasks(
      search: search,
      status: status,
      priority: priority,
    );
    final result = <Map<String, dynamic>>[];
    for (final row in rows) {
      final decoded = jsonDecode(row.payload);
      if (decoded is Map<String, dynamic>) {
        result.add(decoded);
      }
    }
    return result;
  }
}
