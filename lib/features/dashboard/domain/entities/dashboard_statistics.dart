import 'package:equatable/equatable.dart';

/// مفاتيح الحالات كما يرسلها الـ API داخل by_status.
class StatusKeys {
  StatusKeys._();

  static const String notStarted = 'not_started';
  static const String inProgress = 'in_progress';
  static const String blocked = 'blocked';
  static const String completed = 'completed';

  static const String ticketPending = 'pending';
  static const String ticketApproved = 'approved';
  static const String ticketRejected = 'rejected';
  static const String ticketInProgress = 'in_progress';
  static const String ticketCompleted = 'completed';
}

class EmployeeStats extends Equatable {
  const EmployeeStats({
    required this.total,
    required this.active,
    required this.inactive,
  });

  final int total;
  final int active;
  final int inactive;

  @override
  List<Object?> get props => [total, active, inactive];
}

/// عدد إجمالي موزع حسب الحالة (المشاريع وطلبات الموظفين).
class StatusCounts extends Equatable {
  const StatusCounts({required this.total, required this.byStatus});

  final int total;
  final Map<String, int> byStatus;

  int countOf(String status) => byStatus[status] ?? 0;

  @override
  List<Object?> get props => [total, byStatus];
}

class TaskStats extends Equatable {
  const TaskStats({
    required this.total,
    required this.byStatus,
    required this.overdue,
    required this.unassigned,
  });

  final int total;
  final Map<String, int> byStatus;
  final int overdue;
  final int unassigned;

  int countOf(String status) => byStatus[status] ?? 0;

  int get completed => countOf(StatusKeys.completed);

  /// نسبة الإنجاز من 0 إلى 1.
  double get completionRate {
    if (total <= 0) {
      return 0;
    }
    return (completed / total).clamp(0.0, 1.0).toDouble();
  }

  @override
  List<Object?> get props => [total, byStatus, overdue, unassigned];
}

class WorkReportStats extends Equatable {
  const WorkReportStats({
    required this.total,
    required this.today,
    required this.thisWeek,
    required this.thisMonth,
  });

  final int total;
  final int today;
  final int thisWeek;
  final int thisMonth;

  @override
  List<Object?> get props => [total, today, thisWeek, thisMonth];
}

class DashboardStatistics extends Equatable {
  const DashboardStatistics({
    required this.employees,
    required this.projects,
    required this.tasks,
    required this.workReports,
    required this.ticketRequests,
    required this.generatedAt,
  });

  final EmployeeStats employees;
  final StatusCounts projects;
  final TaskStats tasks;
  final WorkReportStats workReports;
  final StatusCounts ticketRequests;
  final DateTime generatedAt;

  @override
  List<Object?> get props => [
        employees,
        projects,
        tasks,
        workReports,
        ticketRequests,
        generatedAt,
      ];
}
