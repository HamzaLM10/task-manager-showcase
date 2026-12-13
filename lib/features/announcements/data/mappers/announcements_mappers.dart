import '../../domain/entities/announcement.dart';

DateTime? _date(Object? raw) {
  if (raw is! String || raw.isEmpty) {
    return null;
  }
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) {
    return null;
  }
  // ISO بالتوقيت العالمي: نعرضه بتوقيت الجهاز.
  return parsed.isUtc ? parsed.toLocal() : parsed;
}

Announcement parseAnnouncement(Map<String, dynamic> json) {
  return Announcement(
    id: json['id'] as int? ?? 0,
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
    audience: AnnouncementAudience.fromApi(json['recipient_mode'] as String?),
    recipientCount: json['recipient_count'] as int? ?? 0,
    createdAt: _date(json['created_at']),
    updatedAt: _date(json['updated_at']),
  );
}

AnnouncementRecipient parseRecipient(Map<String, dynamic> json) {
  final user = json['user'];
  final map = user is Map<String, dynamic> ? user : const <String, dynamic>{};
  final position = map['position'];
  return AnnouncementRecipient(
    userId: map['id'] as int? ?? 0,
    name: map['name'] as String? ?? '',
    avatarUrl: map['avatar_url'] as String?,
    positionName: position is Map<String, dynamic>
        ? position['name'] as String?
        : null,
    readAt: _date(json['read_at']),
  );
}
