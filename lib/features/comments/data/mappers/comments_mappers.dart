import '../../../../core/files/viewable_file.dart';
import '../../../projects/data/mappers/projects_mappers.dart' show parseApiDate;
import '../../domain/entities/comment.dart';

CommentAuthor _parseAuthor(Object? raw) {
  if (raw is! Map<String, dynamic>) {
    return const CommentAuthor(id: 0, name: '');
  }
  final position = raw['position'];
  return CommentAuthor(
    id: raw['id'] as int? ?? 0,
    name: raw['name'] as String? ?? '',
    avatarUrl: raw['avatar_url'] as String?,
    positionName: position is Map<String, dynamic>
        ? position['name'] as String?
        : null,
  );
}

CommentAttachment? _parseAttachment(Object? raw) {
  if (raw is! Map<String, dynamic>) {
    return null;
  }
  final id = raw['id'];
  final url = raw['file_url'];
  if (id is! int || url is! String || url.isEmpty) {
    return null;
  }
  final size = raw['size'];
  return CommentAttachment(
    id: id,
    file: ViewableFile(
      name: raw['file_name'] as String? ?? '',
      url: url,
      mimeType: raw['mime_type'] as String?,
      size: size is num ? size.toInt() : 0,
    ),
  );
}

/// تحويل CommentResource. الحقول الاختيارية (الردود، المرفقات، التفاعلات)
/// تُقرأ بتساهل لأن الـ API لا يضمن وجودها في كل استجابة.
Comment parseComment(Map<String, dynamic> json) {
  final reactions = json['reactions'];
  final counts = <CommentReaction, int>{};
  CommentReaction? mine;
  if (reactions is Map<String, dynamic>) {
    final rawCounts = reactions['counts'];
    if (rawCounts is Map<String, dynamic>) {
      rawCounts.forEach((key, value) {
        final reaction = CommentReaction.fromApi(key);
        if (reaction != null && value is num && value > 0) {
          counts[reaction] = value.toInt();
        }
      });
    }
    mine = CommentReaction.fromApi(reactions['current_user_reaction'] as String?);
  }

  final rawAttachments = json['attachments'];
  final rawReplies = json['replies'];

  return Comment(
    id: json['id'] as int,
    author: _parseAuthor(json['user']),
    body: json['body'] as String?,
    parentId: json['parent_id'] as int?,
    createdAt: parseApiDate(json['created_at']),
    updatedAt: parseApiDate(json['updated_at']),
    attachments: rawAttachments is List
        ? rawAttachments
            .map(_parseAttachment)
            .whereType<CommentAttachment>()
            .toList()
        : const [],
    isRead: json['is_read'] as bool? ?? true,
    reactionCounts: counts,
    myReaction: mine,
    repliesCount: json['replies_count'] as int? ?? 0,
    replies: rawReplies is List
        ? rawReplies
            .whereType<Map<String, dynamic>>()
            .map(parseComment)
            .toList()
        : const [],
  );
}
