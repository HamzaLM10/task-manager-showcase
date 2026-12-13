import 'package:equatable/equatable.dart';

import 'project.dart';
import 'project_enums.dart';

/// فلتر قائمة المشاريع. القيمة null تعني "الكل".
/// [startFrom] و[endTo] هما "من" و"إلى" في فلتر التاريخ.
class ProjectFilter extends Equatable {
  const ProjectFilter({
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

  ProjectFilter withStatus(ProjectStatus? value) {
    return ProjectFilter(
      status: value,
      priority: priority,
      startFrom: startFrom,
      endTo: endTo,
    );
  }

  ProjectFilter withAdvanced({
    ProjectPriority? priority,
    DateTime? startFrom,
    DateTime? endTo,
  }) {
    return ProjectFilter(
      status: status,
      priority: priority,
      startFrom: startFrom,
      endTo: endTo,
    );
  }

  /// هل يطابق المشروع هذا الفلتر؟ نطبّقه محلياً على ما يعيده السيرفر لأن
  /// الـ spec لا يوثّق دلالة start_date و end_date، ويلمّح إلى أن السيرفر قد
  /// يرفض status=blocked و priority=urgent. بهذا تكون النتيجة واحدة متصلاً
  /// وغير متصل. التاريخ على مستوى اليوم: بداية المشروع في أو بعد "من"،
  /// ونهايته في أو قبل "إلى".
  bool matches(Project project) {
    if (status != null && project.status != status) {
      return false;
    }
    if (priority != null && project.priority != priority) {
      return false;
    }
    final from = startFrom;
    if (from != null) {
      final start = project.startDate;
      if (start == null || _day(start).isBefore(_day(from))) {
        return false;
      }
    }
    final to = endTo;
    if (to != null) {
      final end = project.endDate;
      if (end == null || _day(end).isAfter(_day(to))) {
        return false;
      }
    }
    return true;
  }

  List<Project> apply(List<Project> projects) {
    return [
      for (final project in projects)
        if (matches(project)) project,
    ];
  }

  static DateTime _day(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  @override
  List<Object?> get props => [status, priority, startFrom, endTo];
}

/// أرقام بطاقات الملخص (إجمالي، قيد التنفيذ، متوقفة) من القائمة الكاملة.
class ProjectsOverview extends Equatable {
  const ProjectsOverview({
    required this.total,
    required this.inProgress,
    required this.blocked,
  });

  factory ProjectsOverview.from(List<Project> projects) {
    var inProgress = 0;
    var blocked = 0;
    for (final project in projects) {
      if (project.status == ProjectStatus.inProgress) {
        inProgress++;
      } else if (project.status == ProjectStatus.blocked) {
        blocked++;
      }
    }
    return ProjectsOverview(
      total: projects.length,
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
