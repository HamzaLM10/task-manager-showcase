import '../../domain/entities/ticket_request.dart';

/// تحويل JSON الطلبات إلى entities. التحويل متسامح: لا يرمي لو غاب حقل.

DateTime? _date(Object? raw) {
  return raw is String ? DateTime.tryParse(raw)?.toLocal() : null;
}

String? _text(Object? raw) {
  if (raw is! String) {
    return null;
  }
  final trimmed = raw.trim();
  return trimmed.isEmpty ? null : trimmed;
}

TicketPerson? _person(Object? raw) {
  if (raw is! Map<String, dynamic>) {
    return null;
  }
  final id = raw['id'];
  if (id is! int) {
    return null;
  }
  final position = raw['position'];
  final positionName = (position is Map<String, dynamic>
          ? _text(position['name'])
          : null) ??
      _text(raw['professional_title']);
  return TicketPerson(
    id: id,
    name: raw['name'] as String? ?? '',
    avatarUrl: raw['avatar_url'] as String?,
    positionName: positionName,
  );
}

TicketAssignee? _assignee(Object? raw) {
  final person = _person(raw);
  if (person == null || raw is! Map<String, dynamic>) {
    return null;
  }
  final status = raw['status'];
  return TicketAssignee(
    person: person,
    status: status is String ? TicketStatus.fromApi(status) : null,
    completionNote: _text(raw['completion_note']),
  );
}

/// [previous] النسخة السابقة من الطلب نفسه: استجابات المراجعة والإسناد قد
/// تصل بلا علاقات (user و reviewer و assignees)، فنُبقي القديمة بدل تفريغها.
TicketRequest parseTicketRequest(
  Map<String, dynamic> json, {
  TicketRequest? previous,
}) {
  final rawAssignees = json['assignees'];
  final assignees = rawAssignees is List
      ? <TicketAssignee>[
          for (final item in rawAssignees)
            if (_assignee(item) case final assignee?) assignee,
        ]
      : (previous?.assignees ?? const <TicketAssignee>[]);

  return TicketRequest(
    id: json['id'] as int? ?? previous?.id ?? 0,
    title: json['title'] as String? ?? previous?.title ?? '',
    description: json['description'] as String? ?? previous?.description ?? '',
    status: TicketStatus.fromApi(json['status'] as String?),
    assignmentNote: _text(json['assignment_note']),
    rejectionReason: _text(json['rejection_reason']),
    reviewedAt: _date(json['reviewed_at']),
    createdAt: _date(json['created_at']) ?? previous?.createdAt,
    requester: json['user'] is Map<String, dynamic>
        ? _person(json['user'])
        : previous?.requester,
    reviewer: json.containsKey('reviewer')
        ? _person(json['reviewer'])
        : previous?.reviewer,
    assignees: assignees,
  );
}

/// الأحدث أولاً (الطلبات بلا تاريخ في النهاية).
List<TicketRequest> sortTickets(List<TicketRequest> items) {
  return [...items]..sort((a, b) {
      final left = a.createdAt;
      final right = b.createdAt;
      if (left == null && right == null) {
        return b.id.compareTo(a.id);
      }
      if (left == null) {
        return 1;
      }
      if (right == null) {
        return -1;
      }
      final byDate = right.compareTo(left);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
}
