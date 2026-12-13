import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/files/attachment_opener.dart';
import '../../../../core/files/image_thumbnail.dart';
import '../../../../core/files/viewable_file.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/comment.dart';

enum _MenuAction { edit, delete }

/// تعليق واحد أو رد: صورة الكاتب، فقاعة بالاسم والنص والمرفقات، ثم صف
/// إجراءات (تفاعل، رد) وملخّص التفاعلات.
class CommentTile extends StatelessWidget {
  const CommentTile({
    super.key,
    required this.comment,
    required this.isMine,
    required this.isNew,
    required this.canWrite,
    required this.onReact,
    required this.onReply,
    required this.onEdit,
    required this.onDelete,
    this.isReply = false,
  });

  final Comment comment;
  final bool isMine;
  final bool isNew;
  final bool canWrite;
  final bool isReply;
  final ValueChanged<CommentReaction> onReact;
  final VoidCallback onReply;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  Future<void> _pickReaction(BuildContext context) async {
    final picked = await showModalBottomSheet<CommentReaction>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final reaction in CommentReaction.values)
                  InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(sheetContext).pop(reaction),
                    child: Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: comment.myReaction == reaction
                            ? sheetContext.colors.accent.withValues(alpha: 0.25)
                            : null,
                      ),
                      child: Text(
                        reaction.emoji,
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (picked != null) {
      onReact(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final body = comment.body?.trim() ?? '';
    final created = comment.createdAt;
    final mine = comment.myReaction;

    final images = [
      for (final item in comment.attachments)
        if (item.file.kind == FileKind.image) item.file,
    ];
    final others = [
      for (final item in comment.attachments)
        if (item.file.kind != FileKind.image) item.file,
    ];

    final bubble = Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 12),
      decoration: BoxDecoration(
        color: isMine
            ? colors.primary.withValues(alpha: 0.10)
            : colors.surfaceElevated.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isNew ? colors.accent : colors.border,
          width: isNew ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            comment.author.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.primaryText,
                            ),
                          ),
                        ),
                        if (isNew) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.accent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              l10n.commentNew,
                              style: textTheme.labelSmall?.copyWith(
                                color: colors.onPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      [
                        if (created != null)
                          DateFormat.yMMMd(locale).add_jm().format(created),
                        if (comment.isEdited) l10n.commentEdited,
                      ].join(' · '),
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              if (isMine && canWrite)
                PopupMenuButton<_MenuAction>(
                  padding: EdgeInsets.zero,
                  iconSize: 20,
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: colors.secondaryText,
                  ),
                  onSelected: (action) {
                    switch (action) {
                      case _MenuAction.edit:
                        onEdit();
                      case _MenuAction.delete:
                        onDelete();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _MenuAction.edit,
                      child: Text(l10n.edit),
                    ),
                    PopupMenuItem(
                      value: _MenuAction.delete,
                      child: Text(
                        l10n.delete,
                        style: TextStyle(color: colors.danger),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (body.isNotEmpty) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: Text(
                body,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.primaryText,
                  height: 1.5,
                ),
              ),
            ),
          ],
          if (images.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final image in images)
                  GestureDetector(
                    onTap: () => openAttachment(context, image, gallery: images),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 96,
                        height: 96,
                        child: ImageThumbnail(file: image, cacheWidth: 300),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (others.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final file in others)
                  _OtherFileChip(
                    file: file,
                    onTap: () => openAttachment(context, file),
                  ),
              ],
            ),
          ],
        ],
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MemberAvatar(
          name: comment.author.name,
          url: comment.author.avatarUrl,
          size: isReply ? 28 : 36,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bubble,
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 6, top: 4),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  children: [
                    if (canWrite)
                      _ActionButton(
                        label: mine == null ? l10n.commentLike : mine.emoji,
                        highlighted: mine != null,
                        onTap: () => onReact(mine ?? CommentReaction.like),
                        onLongPress: () => _pickReaction(context),
                      ),
                    if (canWrite)
                      _ActionButton(
                        label: l10n.commentReply,
                        onTap: onReply,
                      ),
                    if (comment.reactionTotal > 0)
                      _ReactionSummary(comment: comment),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.onTap,
    this.onLongPress,
    this.highlighted = false,
  });

  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: highlighted ? colors.primary : colors.secondaryText,
              ),
        ),
      ),
    );
  }
}

/// أكثر التفاعلات استعمالاً (حتى ثلاثة) مع المجموع.
class _ReactionSummary extends StatelessWidget {
  const _ReactionSummary({required this.comment});

  final Comment comment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sorted = comment.reactionCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final entry in sorted.take(3))
            Text(entry.key.emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text(
            '${comment.reactionTotal}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primaryText,
                ),
          ),
        ],
      ),
    );
  }
}

class _OtherFileChip extends StatelessWidget {
  const _OtherFileChip({required this.file, required this.onTap});

  final ViewableFile file;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = switch (file.kind) {
      FileKind.video => Icons.play_circle_outline_rounded,
      FileKind.pdf => Icons.picture_as_pdf_rounded,
      _ => Icons.insert_drive_file_rounded,
    };

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 220),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: colors.accent),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                file.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colors.primaryText,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
