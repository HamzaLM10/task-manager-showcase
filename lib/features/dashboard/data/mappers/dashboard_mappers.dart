import '../../domain/entities/dashboard_statistics.dart';
import '../../domain/entities/upcoming_task.dart';
import '../models/dashboard_statistics_model.dart';
import '../models/upcoming_task_model.dart';

extension DashboardStatisticsModelMapper on DashboardStatisticsModel {
  DashboardStatistics toEntity() {
    return DashboardStatistics(
      employees: EmployeeStats(
        total: employees.total,
        active: employees.active,
        inactive: employees.inactive,
      ),
      projects: StatusCounts(
        total: projects.total,
        byStatus: projects.byStatus,
      ),
      tasks: TaskStats(
        total: tasks.total,
        byStatus: tasks.byStatus,
        overdue: tasks.overdue,
        unassigned: tasks.unassigned,
      ),
      workReports: WorkReportStats(
        total: workReports.total,
        today: workReports.today,
        thisWeek: workReports.thisWeek,
        thisMonth: workReports.thisMonth,
      ),
      ticketRequests: StatusCounts(
        total: ticketRequests.total,
        byStatus: ticketRequests.byStatus,
      ),
      generatedAt: _parseDate(generatedAt) ?? DateTime.now(),
    );
  }
}

extension UpcomingTaskModelMapper on UpcomingTaskModel {
  UpcomingTask toEntity() {
    return UpcomingTask(
      id: id,
      title: title,
      priority: TaskPriority.fromApi(priority),
      status: TaskStatus.fromApi(status),
      endDate: _parseDate(endDate),
      projectName: projectName,
    );
  }
}

/// يقبل "2026-11-20 10:00:00" و ISO 8601، ويحوّل أوقات UTC إلى توقيت الجهاز.
DateTime? _parseDate(String? raw) {
  if (raw == null || raw.isEmpty) {
    return null;
  }
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) {
    return null;
  }
  return parsed.isUtc ? parsed.toLocal() : parsed;
}
