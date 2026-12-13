import 'package:equatable/equatable.dart';

import 'project_enums.dart';

/// ملخص مهمة داخل مشروع (GET /projects/{id}/tasks). الـ API لا يعيد هنا
/// المسؤولين ولا المرفقات، فهذه الحقول الخمسة فقط. حالات وأولويات المهام
/// هي نفسها حالات وأولويات المشاريع، فنعيد استعمال الـ enums.
class ProjectTask extends Equatable {
  const ProjectTask({
    required this.id,
    required this.title,
    required this.priority,
    required this.status,
    this.startDate,
    this.endDate,
  });

  final int id;
  final String title;
  final ProjectPriority priority;
  final ProjectStatus status;
  final DateTime? startDate;
  final DateTime? endDate;

  /// متأخرة: لم تكتمل ومضى يوم نهايتها.
  bool isOverdueAt(DateTime now) {
    final end = endDate;
    if (end == null || status == ProjectStatus.completed) {
      return false;
    }
    final endDay = DateTime(end.year, end.month, end.day);
    final today = DateTime(now.year, now.month, now.day);
    return endDay.isBefore(today);
  }

  @override
  List<Object?> get props => [id, title, priority, status, startDate, endDate];
}
