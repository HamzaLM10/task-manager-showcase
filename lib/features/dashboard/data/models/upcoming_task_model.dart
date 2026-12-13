class UpcomingTaskModel {
  const UpcomingTaskModel({
    required this.id,
    required this.title,
    required this.priority,
    required this.status,
    this.endDate,
    this.projectName,
  });

  factory UpcomingTaskModel.fromJson(Map<String, dynamic> json) {
    final project = json['project'];
    return UpcomingTaskModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      priority: json['priority'] as String?,
      status: json['status'] as String?,
      endDate: json['end_date'] as String?,
      projectName: project is Map<String, dynamic>
          ? project['name'] as String?
          : null,
    );
  }

  final int id;
  final String title;
  final String? priority;
  final String? status;
  final String? endDate;
  final String? projectName;
}
