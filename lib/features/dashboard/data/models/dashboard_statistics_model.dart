int _asInt(Object? value) {
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value) ?? 0;
  }
  return 0;
}

/// Laravel يحوّل المصفوفة الفارغة إلى [] بدل {}، لذلك نقبل Map فقط
/// ونعتبر أي شكل آخر خريطة فارغة.
Map<String, int> _asCountMap(Object? raw) {
  if (raw is! Map) {
    return const {};
  }
  return raw.map((key, value) => MapEntry(key.toString(), _asInt(value)));
}

Map<String, dynamic> _asObject(Object? raw) {
  return raw is Map<String, dynamic> ? raw : const <String, dynamic>{};
}

class EmployeeStatsModel {
  const EmployeeStatsModel({
    required this.total,
    required this.active,
    required this.inactive,
  });

  factory EmployeeStatsModel.fromJson(Map<String, dynamic> json) {
    return EmployeeStatsModel(
      total: _asInt(json['total']),
      active: _asInt(json['active']),
      inactive: _asInt(json['inactive']),
    );
  }

  final int total;
  final int active;
  final int inactive;
}

class StatusCountsModel {
  const StatusCountsModel({required this.total, required this.byStatus});

  factory StatusCountsModel.fromJson(Map<String, dynamic> json) {
    return StatusCountsModel(
      total: _asInt(json['total']),
      byStatus: _asCountMap(json['by_status']),
    );
  }

  final int total;
  final Map<String, int> byStatus;
}

class TaskStatsModel {
  const TaskStatsModel({
    required this.total,
    required this.byStatus,
    required this.overdue,
    required this.unassigned,
  });

  factory TaskStatsModel.fromJson(Map<String, dynamic> json) {
    return TaskStatsModel(
      total: _asInt(json['total']),
      byStatus: _asCountMap(json['by_status']),
      overdue: _asInt(json['overdue']),
      unassigned: _asInt(json['unassigned']),
    );
  }

  final int total;
  final Map<String, int> byStatus;
  final int overdue;
  final int unassigned;
}

class WorkReportStatsModel {
  const WorkReportStatsModel({
    required this.total,
    required this.today,
    required this.thisWeek,
    required this.thisMonth,
  });

  factory WorkReportStatsModel.fromJson(Map<String, dynamic> json) {
    return WorkReportStatsModel(
      total: _asInt(json['total']),
      today: _asInt(json['today']),
      thisWeek: _asInt(json['this_week']),
      thisMonth: _asInt(json['this_month']),
    );
  }

  final int total;
  final int today;
  final int thisWeek;
  final int thisMonth;
}

class DashboardStatisticsModel {
  const DashboardStatisticsModel({
    required this.employees,
    required this.projects,
    required this.tasks,
    required this.workReports,
    required this.ticketRequests,
    required this.generatedAt,
  });

  factory DashboardStatisticsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatisticsModel(
      employees: EmployeeStatsModel.fromJson(_asObject(json['employees'])),
      projects: StatusCountsModel.fromJson(_asObject(json['projects'])),
      tasks: TaskStatsModel.fromJson(_asObject(json['tasks'])),
      workReports: WorkReportStatsModel.fromJson(
        _asObject(json['work_reports']),
      ),
      ticketRequests: StatusCountsModel.fromJson(
        _asObject(json['ticket_requests']),
      ),
      generatedAt: json['generated_at'] as String?,
    );
  }

  final EmployeeStatsModel employees;
  final StatusCountsModel projects;
  final TaskStatsModel tasks;
  final WorkReportStatsModel workReports;
  final StatusCountsModel ticketRequests;
  final String? generatedAt;
}
