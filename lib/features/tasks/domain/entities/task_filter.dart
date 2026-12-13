import 'package:equatable/equatable.dart';

import '../../../projects/domain/entities/project_enums.dart';
import 'task.dart';

/// فلتر قائمة المهام. القيمة null تعني "الكل".
class TaskFilter extends Equatable {
  const TaskFilter({
    this.status,
    this.priority,
    this.startFrom,
    this.endTo,
  });

  final ProjectStatus? status;
  final ProjectPriority? priority;
  final DateTime? startFrom;
  final DateTime? endTo;

  bool get isEmpty =>
      status == null && priority == null && startFrom == null && endTo == null;

  /// الفلاتر داخل ورقة التصفية (الأولوية والتاريخ). الحالة لها شرائح خاصة.
  bool get hasAdvanced =>
      priority != null || startFrom != null || endTo != null;

  TaskFilter withStatus(ProjectStatus? value) {
    return TaskFilter(
      status: value,
      priority: priority,
      startFrom: startFrom,
      endTo: endTo,
    );
  }

  TaskFilter withAdvanced({
    ProjectPriority? priority,
    DateTime? startFrom,
    DateTime? endTo,
  }) {
    return TaskFilter(
      status: status,
      priority: priority,
      startFrom: startFrom,
      endTo: endTo,
    );
  }

  /// نطبّقه محلياً (كالمشاريع) فتتطابق النتيجة متصلاً وغير متصل. التاريخ على
  /// مستوى اليوم: بداية المهمة في أو بعد "من"، ونهايتها في أو قبل "إلى".
  bool matches(Task task) {
    if (status != null && task.status != status) {
      return false;
    }
    if (priority != null && task.priority != priority) {
      return false;
    }
    final from = startFrom;
    if (from != null) {
      final start = task.startDate;
      if (start == null || _day(start).isBefore(_day(from))) {
        return false;
      }
    }
    final to = endTo;
    if (to != null) {
      final end = task.endDate;
      if (end == null || _day(end).isAfter(_day(to))) {
        return false;
      }
    }
    return true;
  }

  List<Task> apply(List<Task> tasks) {
    return [
      for (final task in tasks)
        if (matches(task)) task,
    ];
  }

  static DateTime _day(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  @override
  List<Object?> get props => [status, priority, startFrom, endTo];
}

/// أرقام بطاقات الملخص (إجمالي، قيد التنفيذ، متوقفة) من القائمة الكاملة.
class TasksOverview extends Equatable {
  const TasksOverview({
    required this.total,
    required this.inProgress,
    required this.blocked,
  });

  factory TasksOverview.from(List<Task> tasks) {
    var inProgress = 0;
    var blocked = 0;
    for (final task in tasks) {
      if (task.status == ProjectStatus.inProgress) {
        inProgress++;
      } else if (task.status == ProjectStatus.blocked) {
        blocked++;
      }
    }
    return TasksOverview(
      total: tasks.length,
      inProgress: inProgress,
      blocked: blocked,
    );
  }

  final int total;
  final int inProgress;
  final int blocked;

  @override
  List<Object?> get props => [total, inProgress, blocked];
}
