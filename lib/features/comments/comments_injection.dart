import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/datasources/comments_remote_data_source.dart';
import 'data/repositories/comments_repository_impl.dart';
import 'domain/entities/comment.dart';
import 'domain/repositories/comments_repository.dart';
import 'domain/usecases/comments_use_cases.dart';
import 'presentation/cubit/comments_cubit.dart';

void registerCommentsDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<CommentsRemoteDataSource>(
      () => CommentsRemoteDataSource(getIt<ApiClient>()),
    )
    ..registerLazySingleton<CommentsRepository>(
      () => CommentsRepositoryImpl(getIt<CommentsRemoteDataSource>()),
    )
    ..registerLazySingleton<GetCommentsUseCase>(
      () => GetCommentsUseCase(getIt<CommentsRepository>()),
    )
    ..registerLazySingleton<GetRepliesUseCase>(
      () => GetRepliesUseCase(getIt<CommentsRepository>()),
    )
    ..registerLazySingleton<AddCommentUseCase>(
      () => AddCommentUseCase(getIt<CommentsRepository>()),
    )
    ..registerLazySingleton<UpdateCommentUseCase>(
      () => UpdateCommentUseCase(getIt<CommentsRepository>()),
    )
    ..registerLazySingleton<DeleteCommentUseCase>(
      () => DeleteCommentUseCase(getIt<CommentsRepository>()),
    )
    ..registerLazySingleton<SetCommentReactionUseCase>(
      () => SetCommentReactionUseCase(getIt<CommentsRepository>()),
    )
    ..registerLazySingleton<MarkCommentReadUseCase>(
      () => MarkCommentReadUseCase(getIt<CommentsRepository>()),
    )
    // المعامل الأول: ما نعلّق عليه، والثاني: رقم المستخدم الحالي (ليُعرف
    // تعليقاته وما لم يقرأه من تعليقات غيره).
    ..registerFactoryParam<CommentsCubit, CommentTarget, int>(
      (target, currentUserId) => CommentsCubit(
        target: target,
        currentUserId: currentUserId,
        getComments: getIt<GetCommentsUseCase>(),
        getReplies: getIt<GetRepliesUseCase>(),
        addComment: getIt<AddCommentUseCase>(),
        updateComment: getIt<UpdateCommentUseCase>(),
        deleteComment: getIt<DeleteCommentUseCase>(),
        setReaction: getIt<SetCommentReactionUseCase>(),
        markRead: getIt<MarkCommentReadUseCase>(),
      ),
    );
}
