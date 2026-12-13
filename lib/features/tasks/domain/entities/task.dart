import 'package:equatable/equatable.dart';

import '../../../projects/domain/entities/project.dart';
import '../../../projects/domain/entities/project_enums.dart';

/// مشروع المهمة كما يعيده الـ API ({id, name})، أو null للمهمة المستقلة.
class TaskProjectRef extends Equatable {
  const TaskProjectRef({required this.id, required this.name});

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// مسؤول عن المهمة مع حالة إنجازه الخاصة (assignment_status).
class TaskAssignee extends Equatable {
  const TaskAssignee({
    required this.person,
    required this.status,
    this.completedAt,
  });

  final ProjectPerson person;
  final ProjectStatus status;
  final DateTime? completedAt;

  bool get isDone => status == ProjectStatus.completed || completedAt != null;

  @override
  List<Object?> get props => [person, status, completedAt];
}

/// مهمة. حالاتها وأولوياتها هي نفس حالات وأولويات المشاريع في الـ API،
/// فنعيد استعمال الـ enums.
class Task extends Equatable {
  const Task({
    required this.id,
    required this.title,
    required this.priority,
    required this.status,
    this.description,
    this.startDate,
    this.endDate,
    this.project,
    this.creator,
    this.assignees = const [],
    this.attachments = const [],
  });

  final int id;
  final String title;
  final String? description;
  final ProjectPriority priority;
  final ProjectStatus status;
  final DateTime? startDate;
  final DateTime? endDate;
  final TaskProjectRef? project;
  final ProjectPerson? creator;
  final List<TaskAssignee> assignees;
  final List<ProjectAttachment> attachments;

  /// الأشخاص المعيّنون (لصور الفريق).
  List<ProjectPerson> get people => [for (final a in assignees) a.person];

  int get doneCount => assignees.where((a) => a.isDone).length;

  /// نسبة الإنجاز من 0 إلى 1 = المسؤولون الذين أنهوا ÷ كل المسؤولين،
  /// وهي متاحة في الـ API بخلاف المشاريع. المهمة المكتملة 100%.
  double get progress {
    if (status == ProjectStatus.completed) {
      return 1;
    }
    if (assignees.isEmpty) {
      return 0;
    }
    return doneCount / assignees.length;
  }

  /// عدد الأيام التقويمية المتبقية حتى النهاية (سالب إذا انتهت).
  int? daysLeftAt(DateTime now) {
    final end = endDate;
    if (end == null) {
      return null;
    }
    final endDay = DateTime(end.year, end.month, end.day);
    final today = DateTime(now.year, now.month, now.day);
    return (endDay.difference(today).inHours / 24).round();
  }

  /// متأخرة: لم تكتمل ومضى يوم نهايتها (تُحسب محلياً).
  bool isOverdueAt(DateTime now) {
    if (status == ProjectStatus.completed) {
      return false;
    }
    final left = daysLeftAt(now);
    return left != null && left < 0;
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        priority,
        status,
        startDate,
        endDate,
        project,
        creator,
        assignees,
        attachments,
      ];
}
