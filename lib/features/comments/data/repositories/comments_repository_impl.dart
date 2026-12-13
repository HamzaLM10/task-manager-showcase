import '../../../../core/error/result.dart';
import '../../domain/entities/comment.dart';
import '../../domain/repositories/comments_repository.dart';
import '../datasources/comments_remote_data_source.dart';
import '../mappers/comments_mappers.dart';

class CommentsRepositoryImpl implements CommentsRepository {
  const CommentsRepositoryImpl(this._remote);

  final CommentsRemoteDataSource _remote;

  @override
  Future<Result<CommentsPage>> getComments(
    CommentTarget target, {
    int page = 1,
  }) {
    return guardResult(() async {
      final result = await _remote.fetchComments(target, page);
      return CommentsPage(
        comments: result.items.map(parseComment).toList(),
        hasNextPage: result.hasNextPage,
      );
    });
  }

  @override
  Future<Result<List<Comment>>> getReplies(int commentId) {
    return guardResult(() async {
      final items = await _remote.fetchReplies(commentId);
      return items.map(parseComment).toList();
    });
  }

  @override
  Future<Result<Comment>> addComment(
    CommentTarget target, {
    String? body,
    int? parentId,
    List<PickedAttachment> files = const [],
  }) {
    return guardResult(() async {
      final json = await _remote.addComment(
        target,
        body: body,
        parentId: parentId,
        files: files,
      );
      return parseComment(json);
    });
  }

  @override
  Future<Result<Comment>> updateComment(
    int commentId, {
    String? body,
    List<PickedAttachment> newFiles = const [],
    List<int> deleteAttachmentIds = const [],
  }) {
    return guardResult(() async {
      final json = await _remote.updateComment(
        commentId,
        body: body,
        newFiles: newFiles,
        deleteAttachmentIds: deleteAttachmentIds,
      );
      return parseComment(json);
    });
  }

  @override
  Future<Result<void>> deleteComment(int commentId) {
    return guardResult(() => _remote.deleteComment(commentId));
  }

  @override
  Future<Result<Comment>> setReaction(
    int commentId,
    CommentReaction? reaction,
  ) {
    return guardResult(() async {
      final json = reaction == null
          ? await _remote.removeReaction(commentId)
          : await _remote.setReaction(commentId, reaction);
      return parseComment(json);
    });
  }

  @override
  Future<Result<void>> markRead(int commentId) {
    return guardResult(() => _remote.markRead(commentId));
  }
}
