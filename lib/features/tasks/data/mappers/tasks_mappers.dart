import '../../../projects/data/mappers/projects_mappers.dart';
import '../../../projects/domain/entities/project.dart';
import '../../../projects/domain/entities/project_enums.dart';
import '../../domain/entities/task.dart';

ProjectPerson? _parsePerson(Object? raw) {
  if (raw is! Map<String, dynamic>) {
    return null;
  }
  final id = raw['id'];
  if (id is! int) {
    return null;
  }
  final position = raw['position'];
  return ProjectPerson(
    id: id,
    name: raw['name'] as String? ?? '',
    avatarUrl: raw['avatar_url'] as String?,
    positionName: position is Map<String, dynamic>
        ? position['name'] as String?
        : null,
  );
}

TaskAssignee? _parseAssignee(Object? raw) {
  final person = _parsePerson(raw);
  if (person == null || raw is! Map<String, dynamic>) {
    return null;
  }
  return TaskAssignee(
    person: person,
    status: ProjectStatus.fromApi(raw['assignment_status'] as String?),
    completedAt: parseApiDate(raw['completed_at']),
  );
}

TaskProjectRef? _parseProjectRef(Object? raw) {
  if (raw is! Map<String, dynamic>) {
    return null;
  }
  final id = raw['id'];
  if (id is! int) {
    return null;
  }
  return TaskProjectRef(id: id, name: raw['name'] as String? ?? '');
}

/// تحويل JSON المهمة (TaskResource) إلى entity، بتساهل مع الحقول الناقصة.
Task parseTask(Map<String, dynamic> json) {
  final rawAssignees = json['assigned_developers'];
  final rawAttachments = json['attachments'];
  return Task(
    id: json['id'] as int? ?? 0,
    title: json['title'] as String? ?? '',
    description: json['description'] as String?,
    priority: ProjectPriority.fromApi(json['priority'] as String?),
    status: ProjectStatus.fromApi(json['status'] as String?),
    startDate: parseApiDate(json['start_date']),
    endDate: parseApiDate(json['end_date']),
    project: _parseProjectRef(json['project']),
    creator: _parsePerson(json['creator']),
    assignees: rawAssignees is List
        ? [
            for (final item in rawAssignees)
              if (_parseAssignee(item) case final assignee?) assignee,
          ]
        : const [],
    attachments: rawAttachments is List
        ? [
            for (final item in rawAttachments)
              if (parseProjectAttachment(item) case final attachment?)
                attachment,
          ]
        : const [],
  );
}
