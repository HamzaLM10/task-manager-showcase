import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/comment.dart';
import '../../domain/usecases/comments_use_cases.dart';
import 'comments_state.dart';

/// تعليقات عنصر واحد (مشروع الآن، ومهمة لاحقاً). عمليات الكتابة تُرجع
/// [Failure] عند الفشل و null عند النجاح، فيعالجها الـ widget الذي طلبها
/// (مثلاً يُبقي نص المستخدم في صندوق الكتابة إن فشل الإرسال).
class CommentsCubit extends Cubit<CommentsState> {
  CommentsCubit({
    required this.target,
    required this.currentUserId,
    required GetCommentsUseCase getComments,
    required GetRepliesUseCase getReplies,
    required AddCommentUseCase addComment,
    required UpdateCommentUseCase updateComment,
    required DeleteCommentUseCase deleteComment,
    required SetCommentReactionUseCase setReaction,
    required MarkCommentReadUseCase markRead,
  })  : _getComments = getComments,
        _getReplies = getReplies,
        _addComment = addComment,
        _updateComment = updateComment,
        _deleteComment = deleteComment,
        _setReaction = setReaction,
        _markRead = markRead,
        super(const CommentsLoading());

  final CommentTarget target;
  final int currentUserId;
  final GetCommentsUseCase _getComments;
  final GetRepliesUseCase _getReplies;
  final AddCommentUseCase _addComment;
  final UpdateCommentUseCase _updateComment;
  final DeleteCommentUseCase _deleteComment;
  final SetCommentReactionUseCase _setReaction;
  final MarkCommentReadUseCase _markRead;

  /// تحميل أولي أو إعادة محاولة. بعد الفشل نعود إلى شاشة التحميل.
  Future<void> load() async {
    if (state is CommentsFailed) {
      emit(const CommentsLoading());
    }
    await _fetchFirstPage();
  }

  /// تحديث صامت: تبقى القائمة الحالية ظاهرة، وتُستبدل عند وصول الجديد.
  Future<Failure?> refresh() async {
    return _fetchFirstPage();
  }

  Future<Failure?> _fetchFirstPage() async {
    final result = await _getComments(target, page: 1);
    if (isClosed) {
      return null;
    }
    return result.fold(
      (failure) {
        if (state is! CommentsLoaded) {
          emit(CommentsFailed(failure));
        }
        return failure;
      },
      (page) {
        final previous = state;
        final old = previous is CommentsLoaded ? previous : null;
        // نحتفظ بالردود المحمّلة سابقاً إن لم تأتِ مضمّنة في القائمة.
        final comments = [
          for (final comment in page.comments) _keepReplies(comment, old),
        ];
        final fresh = <int>{
          for (final comment in comments) ..._unreadFromOthers(comment),
        };
        emit(
          CommentsLoaded(
            comments: comments,
            hasMore: page.hasNextPage,
            newIds: {...?old?.newIds, ...fresh},
          ),
        );
        _markAllRead(fresh);
        return null;
      },
    );
  }

  Comment _keepReplies(Comment comment, CommentsLoaded? old) {
    if (comment.replies.isNotEmpty || old == null) {
      return comment;
    }
    for (final existing in old.comments) {
      if (existing.id == comment.id) {
        return comment.copyWith(replies: existing.replies);
      }
    }
    return comment;
  }

  Iterable<int> _unreadFromOthers(Comment comment) sync* {
    if (!comment.isRead && comment.author.id != currentUserId) {
      yield comment.id;
    }
    for (final reply in comment.replies) {
      yield* _unreadFromOthers(reply);
    }
  }

  /// نعلّمها مقروءة في السيرفر بصمت، وفشل ذلك لا يهمّ المستخدم.
  void _markAllRead(Set<int> ids) {
    for (final id in ids) {
      _markRead(id);
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! CommentsLoaded ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }
    emit(current.copyWith(isLoadingMore: true));

    final result = await _getComments(target, page: current.nextPage);
    if (isClosed) {
      return;
    }
    final latest = state;
    if (latest is! CommentsLoaded) {
      return;
    }
    result.fold(
      (failure) => emit(latest.copyWith(isLoadingMore: false)),
      (page) {
        final known = {for (final comment in latest.comments) comment.id};
        final added = [
          for (final comment in page.comments)
            if (!known.contains(comment.id)) comment,
        ];
        final fresh = <int>{
          for (final comment in added) ..._unreadFromOthers(comment),
        };
        emit(
          latest.copyWith(
            comments: [...latest.comments, ...added],
            hasMore: page.hasNextPage,
            nextPage: latest.nextPage + 1,
            isLoadingMore: false,
            newIds: {...latest.newIds, ...fresh},
          ),
        );
        _markAllRead(fresh);
      },
    );
  }

  /// يجلب ردود تعليق (حين لا تأتي مضمّنة أو تكون ناقصة).
  Future<Failure?> loadReplies(int commentId) async {
    final current = state;
    if (current is! CommentsLoaded) {
      return null;
    }
    emit(
      current.copyWith(loadingReplies: {...current.loadingReplies, commentId}),
    );

    final result = await _getReplies(commentId);
    if (isClosed) {
      return null;
    }
    final latest = state;
    if (latest is! CommentsLoaded) {
      return null;
    }
    final loading = {...latest.loadingReplies}..remove(commentId);

    return result.fold(
      (failure) {
        emit(latest.copyWith(loadingReplies: loading));
        return failure;
      },
      (loadedReplies) {
        // استجابة الردود قد تغيب عنها بيانات الكاتب: نأخذها من الردود
        // المعروفة لدينا إن وُجدت.
        final known = <int, CommentAuthor>{
          for (final comment in latest.comments)
            if (comment.id == commentId)
              for (final reply in comment.replies) reply.id: reply.author,
        };
        final replies = [
          for (final reply in loadedReplies)
            reply.author.id == 0 && known.containsKey(reply.id)
                ? reply.withAuthor(known[reply.id]!)
                : reply,
        ];
        final fresh = <int>{
          for (final reply in replies) ..._unreadFromOthers(reply),
        };
        emit(
          latest.copyWith(
            comments: [
              for (final comment in latest.comments)
                comment.id == commentId
                    ? comment.copyWith(
                        replies: replies,
                        repliesCount: replies.length,
                      )
                    : comment,
            ],
            loadingReplies: loading,
            newIds: {...latest.newIds, ...fresh},
          ),
        );
        _markAllRead(fresh);
        return null;
      },
    );
  }

  /// إضافة تعليق أو رد ([parentId]). بعد النجاح نحدّث القائمة، وللرد نجلب
  /// ردود أبيه ليظهر فوراً.
  Future<Failure?> add({
    String? body,
    int? parentId,
    List<PickedAttachment> files = const [],
  }) async {
    final result = await _addComment(
      target,
      body: body,
      parentId: parentId,
      files: files,
    );
    final failure = _failureOf(result);
    if (failure != null) {
      return failure;
    }
    final created = result.fold<Comment?>((_) => null, (comment) => comment);
    await refresh();
    if (parentId != null && created != null && !_hasReply(parentId, created.id)) {
      await loadReplies(parentId);
    }
    return null;
  }

  /// هل ردود [parentId] المحمّلة تتضمن الرد [replyId]؟
  bool _hasReply(int parentId, int replyId) {
    final current = state;
    if (current is! CommentsLoaded) {
      return false;
    }
    for (final comment in current.comments) {
      if (comment.id == parentId) {
        return comment.replies.any((reply) => reply.id == replyId);
      }
    }
    return false;
  }

  Future<Failure?> update(
    int commentId, {
    String? body,
    List<PickedAttachment> newFiles = const [],
    List<int> deleteAttachmentIds = const [],
  }) async {
    final result = await _updateComment(
      commentId,
      body: body,
      newFiles: newFiles,
      deleteAttachmentIds: deleteAttachmentIds,
    );
    return result.fold(
      (failure) => failure,
      (updated) {
        _replace(updated);
        return null;
      },
    );
  }

  Future<Failure?> delete(Comment comment) async {
    final result = await _deleteComment(comment.id);
    final failure = _failureOf(result);
    if (failure != null) {
      return failure;
    }
    final current = state;
    if (current is CommentsLoaded) {
      final parentId = comment.parentId;
      emit(
        current.copyWith(
          comments: parentId == null
              ? [
                  for (final item in current.comments)
                    if (item.id != comment.id) item,
                ]
              : [
                  for (final item in current.comments)
                    if (item.id == parentId)
                      item.copyWith(
                        replies: [
                          for (final reply in item.replies)
                            if (reply.id != comment.id) reply,
                        ],
                        repliesCount:
                            item.repliesCount > 0 ? item.repliesCount - 1 : 0,
                      )
                    else
                      item,
                ],
        ),
      );
    }
    return null;
  }

  /// يضبط تفاعل المستخدم. الضغط على التفاعل الحالي نفسه يزيله.
  Future<Failure?> react(Comment comment, CommentReaction reaction) async {
    final remove = comment.myReaction == reaction;
    final result = await _setReaction(comment.id, remove ? null : reaction);
    return result.fold(
      (failure) => failure,
      (updated) {
        _replace(updated);
        return null;
      },
    );
  }

  /// يستبدل تعليقاً بنسخته الجديدة من السيرفر. الاستجابة قد لا تحمل الردود،
  /// فنحتفظ بما لدينا منها.
  void _replace(Comment updated) {
    final current = state;
    if (current is! CommentsLoaded) {
      return;
    }

    Comment merge(Comment old) {
      return Comment(
        id: updated.id,
        // بعض الاستجابات (تفاعل، تعديل) تغيب عنها علاقة الكاتب فيصل
        // author فارغاً (id = 0)، فنُبقي الكاتب الذي نعرفه.
        author: updated.author.id == 0 ? old.author : updated.author,
        body: updated.body,
        parentId: updated.parentId,
        createdAt: updated.createdAt,
        updatedAt: updated.updatedAt,
        attachments: updated.attachments,
        isRead: updated.isRead,
        reactionCounts: updated.reactionCounts,
        myReaction: updated.myReaction,
        repliesCount: updated.repliesCount > old.repliesCount
            ? updated.repliesCount
            : old.repliesCount,
        replies: updated.replies.isNotEmpty ? updated.replies : old.replies,
      );
    }

    emit(
      current.copyWith(
        comments: [
          for (final comment in current.comments)
            if (comment.id == updated.id)
              merge(comment)
            else
              comment.copyWith(
                replies: [
                  for (final reply in comment.replies)
                    reply.id == updated.id ? merge(reply) : reply,
                ],
              ),
        ],
      ),
    );
  }

  Failure? _failureOf<T>(Result<T> result) {
    return result.fold<Failure?>((failure) => failure, (_) => null);
  }
}
