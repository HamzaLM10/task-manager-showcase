import '../../domain/entities/invitation.dart';
import '../../domain/entities/member.dart';
import '../../domain/entities/position.dart';

/// تحويل JSON القادم من السيرفر إلى entities. كل الحقول تُقرأ بتساهل
/// حتى لا يسقط التطبيق لو غاب حقل اختياري.

PositionRef? _parsePositionRef(Object? raw) {
  if (raw is! Map<String, dynamic>) {
    return null;
  }
  final id = raw['id'];
  if (id is! int) {
    return null;
  }
  return PositionRef(id: id, name: raw['name'] as String? ?? '');
}

DateTime? _parseDate(Object? raw) {
  return raw is String ? DateTime.tryParse(raw) : null;
}

Member parseMember(Map<String, dynamic> json) {
  return Member(
    id: json['id'] as int? ?? 0,
    name: json['name'] as String? ?? '',
    email: json['email'] as String?,
    role: json['role'] as String? ?? '',
    isActive: json['is_active'] as bool? ?? true,
    avatarUrl: json['avatar_url'] as String?,
    position: _parsePositionRef(json['position']),
    createdAt: _parseDate(json['created_at']),
  );
}

Position parsePosition(Map<String, dynamic> json) {
  return Position(
    id: json['id'] as int? ?? 0,
    name: json['name'] as String? ?? '',
    isActive: json['is_active'] as bool? ?? true,
    createdAt: _parseDate(json['created_at']),
  );
}

Invitation parseInvitation(Map<String, dynamic> json) {
  final rawStatus = json['status'] as String? ?? '';
  final invitedBy = json['invited_by'];
  return Invitation(
    id: json['id'] as int? ?? 0,
    email: json['email'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    channel: InvitationChannel.parse(json['channel'] as String?),
    assignedRoles: _parseRoleNames(json['assigned_roles']),
    deliveryFailed: json['delivery'] is Map &&
        (json['delivery'] as Map)['failed'] == true,
    role: json['role'] as String? ?? '',
    status: InvitationStatus.parse(rawStatus),
    rawStatus: rawStatus,
    position: _parsePositionRef(json['position']),
    invitedByName:
        invitedBy is Map<String, dynamic> ? invitedBy['name'] as String? : null,
    expiresAt: _parseDate(json['expires_at']),
    createdAt: _parseDate(json['created_at']),
  );
}

List<String> _parseRoleNames(Object? raw) {
  if (raw is! List) {
    return const [];
  }
  return [
    for (final item in raw)
      if (item is Map && item['name'] is String) item['name'] as String,
  ];
}

/// المعلّقة أولاً، ثم الأحدث.
List<Invitation> sortInvitations(List<Invitation> items) {
  final epoch = DateTime.fromMillisecondsSinceEpoch(0);
  return [...items]..sort((a, b) {
      final rankA = a.isPending ? 0 : 1;
      final rankB = b.isPending ? 0 : 1;
      if (rankA != rankB) {
        return rankA - rankB;
      }
      return (b.createdAt ?? epoch).compareTo(a.createdAt ?? epoch);
    });
}
