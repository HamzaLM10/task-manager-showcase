import '../../../../core/error/result.dart';
import '../entities/comment.dart';
import '../repositories/comments_repository.dart';

class GetCommentsUseCase {
  const GetCommentsUseCase(this._repository);

  final CommentsRepository _repository;

  Future<Result<CommentsPage>> call(CommentTarget target, {int page = 1}) {
    return _repository.getComments(target, page: page);
  }
}

class GetRepliesUseCase {
  const GetRepliesUseCase(this._repository);

  final CommentsRepository _repository;

  Future<Result<List<Comment>>> call(int commentId) {
    return _repository.getReplies(commentId);
  }
}

class AddCommentUseCase {
  const AddCommentUseCase(this._repository);

  final CommentsRepository _repository;

  Future<Result<Comment>> call(
    CommentTarget target, {
    String? body,
    int? parentId,
    List<PickedAttachment> files = const [],
  }) {
    return _repository.addComment(
      target,
      body: body,
      parentId: parentId,
      files: files,
    );
  }
}

class UpdateCommentUseCase {
  const UpdateCommentUseCase(this._repository);

  final CommentsRepository _repository;

  Future<Result<Comment>> call(
    int commentId, {
    String? body,
    List<PickedAttachment> newFiles = const [],
    List<int> deleteAttachmentIds = const [],
  }) {
    return _repository.updateComment(
      commentId,
      body: body,
      newFiles: newFiles,
      deleteAttachmentIds: deleteAttachmentIds,
    );
  }
}

class DeleteCommentUseCase {
  const DeleteCommentUseCase(this._repository);

  final CommentsRepository _repository;

  Future<Result<void>> call(int commentId) {
    return _repository.deleteComment(commentId);
  }
}

class SetCommentReactionUseCase {
  const SetCommentReactionUseCase(this._repository);

  final CommentsRepository _repository;

  Future<Result<Comment>> call(int commentId, CommentReaction? reaction) {
    return _repository.setReaction(commentId, reaction);
  }
}

class MarkCommentReadUseCase {
  const MarkCommentReadUseCase(this._repository);

  final CommentsRepository _repository;

  Future<Result<void>> call(int commentId) => _repository.markRead(commentId);
}
