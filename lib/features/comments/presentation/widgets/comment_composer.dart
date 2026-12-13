import 'dart:io' show File;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/comment.dart';
import '../cubit/comments_cubit.dart';
import 'comment_composer_controller.dart';

/// صندوق كتابة التعليق: نص متعدد الأسطر، إرفاق ملفات، وشريط يبيّن وضع الرد
/// أو التعديل. يحتاج [CommentsCubit] أعلاه في الشجرة.
class CommentComposer extends StatelessWidget {
  const CommentComposer({super.key, required this.controller});

  final CommentComposerController controller;

  Future<void> _pickFiles(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await FilePicker.pickFiles();
    if (result == null || result.isEmpty || !context.mounted) {
      return;
    }

    final accepted = <PickedAttachment>[];
    for (final file in result) {
      final path = file.path;
      if (path == null) {
        continue;
      }
      final size = await File(path).length();
      if (size > CommentComposerController.maxFileBytes) {
        if (context.mounted) {
          showMessage(context, l10n.commentFileTooLarge(file.name));
        }
        continue;
      }
      accepted.add(
        PickedAttachment(path: path, name: file.name, size: size),
      );
    }

    if (!context.mounted) {
      return;
    }
    final rejected = controller.addFiles(accepted);
    if (rejected > 0) {
      showMessage(
        context,
        l10n.commentMaxFiles(CommentComposerController.maxFiles),
      );
    }
  }

  Future<void> _submit(BuildContext context) async {
    final cubit = context.read<CommentsCubit>();
    final editing = controller.editing;
    final body = controller.text.text.trim();

    controller.setSending(true);
    final failure = editing != null
        ? await cubit.update(
            editing.id,
            body: body,
            newFiles: controller.files,
            deleteAttachmentIds: controller.removedAttachmentIds.toList(),
          )
        : await cubit.add(
            body: body,
            parentId: controller.replyTo?.parentId ?? controller.replyTo?.id,
            files: controller.files,
          );
    controller.setSending(false);

    if (!context.mounted) {
      return;
    }
    if (failure != null) {
      // نُبقي النص والملفات كما هي ليعيد المستخدم المحاولة.
      showFailure(context, failure);
      return;
    }
    controller.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final l10n = AppLocalizations.of(context)!;
        final textTheme = Theme.of(context).textTheme;
        final replyTo = controller.replyTo;
        final editing = controller.editing;
        final banner = editing != null
            ? l10n.commentEditing
            : replyTo != null
                ? l10n.commentReplyingTo(replyTo.author.name)
                : null;

        return Container(
          decoration: BoxDecoration(
            color: colors.background,
            border: Border(top: BorderSide(color: colors.border)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (banner != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Icon(
                            editing != null
                                ? Icons.edit_outlined
                                : Icons.reply_rounded,
                            size: 16,
                            color: colors.accent,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              banner,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelMedium?.copyWith(
                                color: colors.secondaryText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          InkWell(
                            customBorder: const CircleBorder(),
                            onTap: controller.isSending ? null : controller.clear,
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: colors.secondaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (controller.files.isNotEmpty ||
                      controller.keptAttachments.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SizedBox(
                        height: 34,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (final attachment in controller.keptAttachments)
                              _FileChip(
                                name: attachment.file.name,
                                onRemove: controller.isSending
                                    ? null
                                    : () => controller.removeExisting(attachment),
                              ),
                            for (final file in controller.files)
                              _FileChip(
                                name: file.name,
                                onRemove: controller.isSending
                                    ? null
                                    : () => controller.removeFile(file),
                              ),
                          ],
                        ),
                      ),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: l10n.commentAttach,
                        onPressed:
                            controller.isSending ? null : () => _pickFiles(context),
                        icon: Icon(
                          Icons.attach_file_rounded,
                          color: colors.secondaryText,
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: controller.text,
                          focusNode: controller.focusNode,
                          enabled: !controller.isSending,
                          minLines: 1,
                          maxLines: 5,
                          maxLength: 5000,
                          textInputAction: TextInputAction.newline,
                          keyboardType: TextInputType.multiline,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.primaryText,
                          ),
                          decoration: InputDecoration(
                            hintText: replyTo != null
                                ? l10n.commentReplyHint
                                : l10n.commentHint,
                            counterText: '',
                            isDense: true,
                            filled: true,
                            fillColor: colors.inputBackground,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                              borderSide: BorderSide(color: colors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                              borderSide: BorderSide(color: colors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                              borderSide: BorderSide(color: colors.primary),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 44,
                        height: 44,
                        child: controller.isSending
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: CircularProgressIndicator(strokeWidth: 2.5),
                              )
                            : IconButton.filled(
                                tooltip: l10n.commentSend,
                                onPressed: controller.canSend
                                    ? () => _submit(context)
                                    : null,
                                style: IconButton.styleFrom(
                                  backgroundColor: colors.primary,
                                  foregroundColor: colors.onPrimary,
                                  disabledBackgroundColor:
                                      colors.surfaceElevated,
                                ),
                                // السهم يتجه مع اتجاه الكتابة.
                                icon: Transform.flip(
                                  flipX: Directionality.of(context) ==
                                      TextDirection.rtl,
                                  child: const Icon(Icons.send_rounded, size: 20),
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FileChip extends StatelessWidget {
  const _FileChip({required this.name, required this.onRemove});

  final String name;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      margin: const EdgeInsetsDirectional.only(end: 8),
      padding: const EdgeInsetsDirectional.only(start: 10, end: 4),
      constraints: const BoxConstraints(maxWidth: 190),
      decoration: BoxDecoration(
        color: colors.surfaceElevated.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.insert_drive_file_rounded, size: 15, color: colors.accent),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.primaryText,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          InkWell(
            customBorder: const CircleBorder(),
            onTap: onRemove,
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Icon(
                Icons.close_rounded,
                size: 15,
                color: colors.secondaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
