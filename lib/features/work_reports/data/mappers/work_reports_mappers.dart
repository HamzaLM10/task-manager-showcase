import '../../../projects/data/mappers/projects_mappers.dart';
import '../../domain/entities/work_report.dart';

ReportAuthor _parseAuthor(Object? raw) {
  final map = raw is Map<String, dynamic> ? raw : const <String, dynamic>{};
  final position = map['position'];
  return ReportAuthor(
    id: map['id'] as int? ?? 0,
    name: map['name'] as String? ?? '',
    avatarUrl: map['avatar_url'] as String?,
    positionName:
        position is Map<String, dynamic> ? position['name'] as String? : null,
  );
}

/// [titleKey] هو مفتاح الاسم: `name` للمشاريع و`title` للمهام. [description]
/// في عنصر التقرير هو ما كتبه الموظف عن هذا المشروع أو المهمة.
List<ReportContext> _parseContexts(Object? raw, String titleKey) {
  if (raw is! List) {
    return const [];
  }
  return [
    for (final item in raw)
      if (item is Map<String, dynamic>)
        ReportContext(
          id: item['id'] as int? ?? 0,
          title: item[titleKey] as String? ?? '',
          note: item['description'] as String?,
        ),
  ];
}

/// تحويل JSON التقرير إلى entity. كل الحقول تُقرأ بتساهل ولا يُرمى أبداً.
WorkReport parseWorkReport(Map<String, dynamic> json) {
  final rawAttachments = json['attachments'];
  return WorkReport(
    id: json['id'] as int? ?? 0,
    author: _parseAuthor(json['author']),
    status: json['status'] as String? ?? '',
    description: json['description'] as String?,
    createdAt: parseApiDate(json['created_at']),
    updatedAt: parseApiDate(json['updated_at']),
    submittedAt: parseApiDate(json['submitted_at']),
    projects: _parseContexts(json['projects'], 'name'),
    tasks: _parseContexts(json['tasks'], 'title'),
    attachments: rawAttachments is List
        ? [
            for (final item in rawAttachments)
              if (parseProjectAttachment(item) case final attachment?)
                attachment,
          ]
        : const [],
  );
}

/// الأحدث أولاً (بتاريخ الإنشاء، ثم الرقم).
int compareReportsNewestFirst(WorkReport a, WorkReport b) {
  final dateA = a.createdAt;
  final dateB = b.createdAt;
  if (dateA != null && dateB != null) {
    final byDate = dateB.compareTo(dateA);
    if (byDate != 0) {
      return byDate;
    }
  } else if (dateA != null) {
    return -1;
  } else if (dateB != null) {
    return 1;
  }
  return b.id.compareTo(a.id);
}
