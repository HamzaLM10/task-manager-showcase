import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../mappers/projects_mappers.dart';

/// كاش المشاريع في جدول Drift حقيقي (ProjectRows). الأعمدة للبحث والفلترة،
/// و payload يحفظ JSON الكامل.
class ProjectsLocalDataSource {
  const ProjectsLocalDataSource(this._database);

  final AppDatabase _database;

  /// يستبدل المحفوظ بالقائمة الكاملة الجديدة، محافظاً على ترتيب السيرفر.
  Future<void> saveAll(List<Map<String, dynamic>> projects) {
    final now = DateTime.now();
    final rows = <ProjectRowsCompanion>[];
    for (var index = 0; index < projects.length; index++) {
      final json = projects[index];
      final id = json['id'];
      if (id is! int) {
        continue;
      }
      rows.add(
        ProjectRowsCompanion(
          id: Value(id),
          position: Value(index),
          name: Value(json['name'] as String? ?? ''),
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
    return _database.replaceProjects(rows);
  }

  /// يقرأ المشاريع المحفوظة. بلا معاملات يعيد الكل. التاريخ لا يُفلتر هنا بل
  /// في ProjectFilter حتى تكون دلالته واحدة متصلاً وغير متصل.
  Future<List<Map<String, dynamic>>> read({
    String? search,
    String? status,
    String? priority,
  }) async {
    final rows = await _database.queryProjects(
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
