import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/comment.dart';

sealed class CommentsState extends Equatable {
  const CommentsState();

  @override
  List<Object?> get props => [];
}

final class CommentsLoading extends CommentsState {
  const CommentsLoading();
}

final class CommentsFailed extends CommentsState {
  const CommentsFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class CommentsLoaded extends CommentsState {
  const CommentsLoaded({
    required this.comments,
    this.hasMore = false,
    this.nextPage = 2,
    this.isLoadingMore = false,
    this.newIds = const {},
    this.loadingReplies = const {},
  });

  /// التعليقات الرئيسية بترتيب السيرفر، وردود كل تعليق داخله.
  final List<Comment> comments;
  final bool hasMore;
  final int nextPage;
  final bool isLoadingMore;

  /// تعليقات غير مقروءة من الآخرين وقت التحميل: نُبقي علامة "جديد" عليها
  /// طوال الجلسة بعد أن نعلّمها مقروءة في السيرفر.
  final Set<int> newIds;

  /// تعليقات يجري جلب ردودها.
  final Set<int> loadingReplies;

  CommentsLoaded copyWith({
    List<Comment>? comments,
    bool? hasMore,
    int? nextPage,
    bool? isLoadingMore,
    Set<int>? newIds,
    Set<int>? loadingReplies,
  }) {
    return CommentsLoaded(
      comments: comments ?? this.comments,
      hasMore: hasMore ?? this.hasMore,
      nextPage: nextPage ?? this.nextPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      newIds: newIds ?? this.newIds,
      loadingReplies: loadingReplies ?? this.loadingReplies,
    );
  }

  @override
  List<Object?> get props => [
        comments,
        hasMore,
        nextPage,
        isLoadingMore,
        newIds,
        loadingReplies,
      ];
}
