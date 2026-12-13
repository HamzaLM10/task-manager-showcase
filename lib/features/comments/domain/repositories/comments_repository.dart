import '../../../../core/error/result.dart';
import '../entities/comment.dart';

abstract interface class CommentsRepository {
  Future<Result<CommentsPage>> getComments(CommentTarget target, {int page = 1});

  /// كل ردود تعليق (حتى 100).
  Future<Result<List<Comment>>> getReplies(int commentId);

  Future<Result<Comment>> addComment(
    CommentTarget target, {
    String? body,
    int? parentId,
    List<PickedAttachment> files = const [],
  });

  Future<Result<Comment>> updateComment(
    int commentId, {
    String? body,
    List<PickedAttachment> newFiles = const [],
    List<int> deleteAttachmentIds = const [],
  });

  Future<Result<void>> deleteComment(int commentId);

  /// [reaction] = null يزيل تفاعل المستخدم.
  Future<Result<Comment>> setReaction(int commentId, CommentReaction? reaction);

  Future<Result<void>> markRead(int commentId);
}
