import 'package:equatable/equatable.dart';

import '../../../../core/files/picked_attachment.dart';
import '../../../../core/files/viewable_file.dart';

// تبقى متاحة لمن يستورد هذا الملف (كانت معرّفة هنا سابقاً).
export '../../../../core/files/picked_attachment.dart';

/// ما تُعلَّق عليه التعليقات. الـ API يستعمل مساراً واحداً لكل الأنواع:
/// GET/POST /{type}/{id}/comments. اسم النوع للمشاريع غير موثّق صراحة في
/// الـ spec، فهو ثابت واحد هنا يسهل تغييره.
class CommentTarget extends Equatable {
  const CommentTarget({required this.type, required this.id});

  const CommentTarget.project(int projectId)
      : type = 'projects',
        id = projectId;

  const CommentTarget.task(int taskId)
      : type = 'tasks',
        id = taskId;

  /// تقرير عمل. اسم النوع في المسار غير موثّق في الـ spec (يُرجَّح
  /// `work-reports` كبقية المسارات)؛ إن رفضه السيرفر (404 أو 422) غيّر
  /// القيمة هنا فقط (جرّب `work_reports`).
  const CommentTarget.workReport(int reportId)
      : type = 'work-reports',
        id = reportId;

  final String type;
  final int id;

  @override
  List<Object?> get props => [type, id];
}

/// أنواع التفاعل التي يقبلها الـ API (CommentReactionType).
enum CommentReaction {
  like('like', '👍'),
  love('love', '❤️'),
  haha('haha', '😂'),
  wow('wow', '😮'),
  sad('sad', '😢'),
  angry('angry', '😡');

  const CommentReaction(this.apiValue, this.emoji);

  final String apiValue;
  final String emoji;

  static CommentReaction? fromApi(String? value) {
    for (final reaction in CommentReaction.values) {
      if (reaction.apiValue == value) {
        return reaction;
      }
    }
    return null;
  }
}

class CommentAuthor extends Equatable {
  const CommentAuthor({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.positionName,
  });

  final int id;
  final String name;
  final String? avatarUrl;
  final String? positionName;

  @override
  List<Object?> get props => [id, name, avatarUrl, positionName];
}

/// مرفق تعليق. [id] مطلوب لحذفه عند التعديل.
class CommentAttachment extends Equatable {
  const CommentAttachment({required this.id, required this.file});

  final int id;
  final ViewableFile file;

  @override
  List<Object?> get props => [id, file];
}

class Comment extends Equatable {
  const Comment({
    required this.id,
    required this.author,
    this.body,
    this.parentId,
    this.createdAt,
    this.updatedAt,
    this.attachments = const [],
    this.isRead = true,
    this.reactionCounts = const {},
    this.myReaction,
    this.repliesCount = 0,
    this.replies = const [],
  });

  final int id;
  final CommentAuthor author;
  final String? body;
  final int? parentId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<CommentAttachment> attachments;
  final bool isRead;
  final Map<CommentReaction, int> reactionCounts;
  final CommentReaction? myReaction;
  final int repliesCount;
  final List<Comment> replies;

  int get reactionTotal =>
      reactionCounts.values.fold(0, (sum, count) => sum + count);

  /// عُدّل بعد إنشائه بفارق يتجاوز دقيقة (لتجاهل فرق حفظ نفس اللحظة).
  bool get isEdited {
    final created = createdAt;
    final updated = updatedAt;
    if (created == null || updated == null) {
      return false;
    }
    return updated.difference(created).inSeconds > 60;
  }

  Comment withAuthor(CommentAuthor newAuthor) {
    return Comment(
      id: id,
      author: newAuthor,
      body: body,
      parentId: parentId,
      createdAt: createdAt,
      updatedAt: updatedAt,
      attachments: attachments,
      isRead: isRead,
      reactionCounts: reactionCounts,
      myReaction: myReaction,
      repliesCount: repliesCount,
      replies: replies,
    );
  }

  Comment copyWith({
    String? body,
    List<CommentAttachment>? attachments,
    Map<CommentReaction, int>? reactionCounts,
    CommentReaction? myReaction,
    bool clearMyReaction = false,
    int? repliesCount,
    List<Comment>? replies,
  }) {
    return Comment(
      id: id,
      author: author,
      body: body ?? this.body,
      parentId: parentId,
      createdAt: createdAt,
      updatedAt: updatedAt,
      attachments: attachments ?? this.attachments,
      isRead: isRead,
      reactionCounts: reactionCounts ?? this.reactionCounts,
      myReaction: clearMyReaction ? null : (myReaction ?? this.myReaction),
      repliesCount: repliesCount ?? this.repliesCount,
      replies: replies ?? this.replies,
    );
  }

  @override
  List<Object?> get props => [
        id,
        author,
        body,
        parentId,
        createdAt,
        updatedAt,
        attachments,
        isRead,
        reactionCounts,
        myReaction,
        repliesCount,
        replies,
      ];
}

/// صفحة من التعليقات مع معرفة وجود صفحة تالية.
class CommentsPage extends Equatable {
  const CommentsPage({required this.comments, required this.hasNextPage});

  final List<Comment> comments;
  final bool hasNextPage;

  @override
  List<Object?> get props => [comments, hasNextPage];
}
