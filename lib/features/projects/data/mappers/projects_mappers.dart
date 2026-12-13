import '../../domain/entities/project.dart';
import '../../domain/entities/project_enums.dart';
import '../../domain/entities/project_task.dart';

/// يقبل "2026-11-20 10:00:00" و ISO 8601، ويحوّل أوقات UTC إلى توقيت الجهاز.
DateTime? parseApiDate(Object? raw) {
  if (raw is! String || raw.isEmpty) {
    return null;
  }
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) {
    return null;
  }
  return parsed.isUtc ? parsed.toLocal() : parsed;
}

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

/// مرفق من AttachmentResource، أو null إن كان ناقصاً.
ProjectAttachment? parseProjectAttachment(Object? raw) {
  if (raw is! Map<String, dynamic>) {
    return null;
  }
  final id = raw['id'];
  final url = raw['file_url'];
  if (id is! int || url is! String || url.isEmpty) {
    return null;
  }
  final size = raw['size'];
  return ProjectAttachment(
    id: id,
    fileName: raw['file_name'] as String? ?? '',
    fileUrl: url,
    size: size is num ? size.toInt() : 0,
    mimeType: raw['mime_type'] as String?,
    source: raw['source'] as String?,
  );
}

/// تحويل JSON المشروع إلى entity. كل الحقول تُقرأ بتساهل حتى لا يسقط
/// التطبيق لو غاب حقل اختياري.
Project parseProject(Map<String, dynamic> json) {
  final rawDevelopers = json['assigned_developers'];
  final rawAttachments = json['attachments'];
  return Project(
    id: json['id'] as int? ?? 0,
    name: json['name'] as String? ?? '',
    description: json['description'] as String?,
    priority: ProjectPriority.fromApi(json['priority'] as String?),
    status: ProjectStatus.fromApi(json['status'] as String?),
    startDate: parseApiDate(json['start_date']),
    endDate: parseApiDate(json['end_date']),
    creator: _parsePerson(json['creator']),
    developers: rawDevelopers is List
        ? [
            for (final item in rawDevelopers)
              if (_parsePerson(item) case final person?) person,
          ]
        : const [],
    attachments: rawAttachments is List
        ? [
            for (final item in rawAttachments)
              if (parseProjectAttachment(item) case final attachment?) attachment,
          ]
        : const [],
  );
}

/// ملخص مهمة من GET /projects/{id}/tasks.
ProjectTask parseProjectTask(Map<String, dynamic> json) {
  return ProjectTask(
    id: json['id'] as int? ?? 0,
    title: json['title'] as String? ?? '',
    priority: ProjectPriority.fromApi(json['priority'] as String?),
    status: ProjectStatus.fromApi(json['status'] as String?),
    startDate: parseApiDate(json['start_date']),
    endDate: parseApiDate(json['end_date']),
  );
}
