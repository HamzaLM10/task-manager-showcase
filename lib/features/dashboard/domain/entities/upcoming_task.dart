import 'package:equatable/equatable.dart';

enum TaskPriority {
  low,
  medium,
  high,
  urgent;

  static TaskPriority fromApi(String? value) {
    return switch (value) {
      'low' => TaskPriority.low,
      'high' => TaskPriority.high,
      'urgent' => TaskPriority.urgent,
      _ => TaskPriority.medium,
    };
  }
}

enum TaskStatus {
  notStarted,
  inProgress,
  blocked,
  completed;

  static TaskStatus fromApi(String? value) {
    return switch (value) {
      'in_progress' => TaskStatus.inProgress,
      'blocked' => TaskStatus.blocked,
      'completed' => TaskStatus.completed,
      _ => TaskStatus.notStarted,
    };
  }
}

/// مهمة مختصرة تظهر في قسم "المهام القادمة" في الصفحة الرئيسية.
class UpcomingTask extends Equatable {
  const UpcomingTask({
    required this.id,
    required this.title,
    required this.priority,
    required this.status,
    this.endDate,
    this.projectName,
  });

  final int id;
  final String title;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime? endDate;
  final String? projectName;

  @override
  List<Object?> get props => [
        id,
        title,
        priority,
        status,
        endDate,
        projectName,
      ];
}
