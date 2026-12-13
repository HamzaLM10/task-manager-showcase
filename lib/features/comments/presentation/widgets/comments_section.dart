import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/comment.dart';
import '../cubit/comments_cubit.dart';
import '../cubit/comments_state.dart';
import 'comment_composer_controller.dart';
import 'comment_tile.dart';

/// قائمة التعليقات داخل تبويب التعليقات. صندوق الكتابة منفصل (يُثبَّت أسفل
/// الصفحة) ويتشارك معها [composer] لبدء الرد والتعديل.
class CommentsSection extends StatelessWidget {
  const CommentsSection({
    super.key,
    required this.composer,
    required this.canWrite,
  });

  final CommentComposerController composer;
  final bool canWrite;

  Future<void> _run(BuildContext context, Future<Failure?> action) async {
    final failure = await action;
    if (failure != null && context.mounted) {
      showFailure(context, failure);
    }
  }

  Future<void> _confirmDelete(BuildContext context, Comment comment) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<CommentsCubit>();
    final confirmed = await confirmDialog(
      context,
      title: l10n.commentDeleteTitle,
      body: l10n.commentDeleteBody,
      confirmLabel: l10n.delete,
      destructive: true,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    if (composer.editing?.id == comment.id) {
      composer.clear();
    }
    await _run(context, cubit.delete(comment));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CommentsCubit>();

    return BlocBuilder<CommentsCubit, CommentsState>(
      builder: (context, state) {
        return switch (state) {
          CommentsLoading() => const _CommentsSkeleton(),
          CommentsFailed(:final failure) =>
            ErrorRetryView(failure: failure, onRetry: cubit.load),
          CommentsLoaded loaded => _loaded(context, cubit, loaded),
        };
      },
    );
  }

  Widget _loaded(
    BuildContext context,
    CommentsCubit cubit,
    CommentsLoaded state,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    if (state.comments.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: EmptyStateView(
          icon: Icons.chat_bubble_outline_rounded,
          message: canWrite ? l10n.commentsEmptyHint : l10n.commentsEmpty,
        ),
      );
    }

    CommentTile tile(Comment comment, {bool isReply = false}) {
      return CommentTile(
        comment: comment,
        isReply: isReply,
        isMine: comment.author.id == cubit.currentUserId,
        isNew: state.newIds.contains(comment.id),
        canWrite: canWrite,
        onReact: (reaction) =>
            _run(context, cubit.react(comment, reaction)),
        onReply: () => composer.startReply(comment),
        onEdit: () => composer.startEdit(comment),
        onDelete: () => _confirmDelete(context, comment),
      );
    }

    return Column(
      children: [
        for (final comment in state.comments) ...[
          tile(comment),
          if (comment.replies.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 34, top: 10),
              child: Column(
                children: [
                  for (final reply in comment.replies) ...[
                    tile(reply, isReply: true),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          if (comment.repliesCount > comment.replies.length)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 34, top: 4),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: state.loadingReplies.contains(comment.id)
                    ? const Padding(
                        padding: EdgeInsets.all(10),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : TextButton.icon(
                        onPressed: () =>
                            _run(context, cubit.loadReplies(comment.id)),
                        icon: Icon(
                          Icons.subdirectory_arrow_right_rounded,
                          size: 18,
                          color: colors.accent,
                        ),
                        label: Text(
                          l10n.commentViewReplies(comment.repliesCount),
                        ),
                      ),
              ),
            ),
          const SizedBox(height: AppSpacing.card),
        ],
        if (state.hasMore)
          state.isLoadingMore
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : OutlinedButton(
                  onPressed: cubit.loadMore,
                  child: Text(l10n.commentLoadMore),
                ),
      ],
    );
  }
}

class _CommentsSkeleton extends StatelessWidget {
  const _CommentsSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget row() {
      return const Padding(
        padding: EdgeInsets.only(bottom: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 36, height: 36, circle: true),
            SizedBox(width: 10),
            Expanded(child: SkeletonBox(height: 84, radius: 18)),
          ],
        ),
      );
    }

    return SkeletonPulse(
      child: Column(children: [row(), row(), row()]),
    );
  }
}
