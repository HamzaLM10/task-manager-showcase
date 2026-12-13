import 'package:flutter/material.dart';

import '../../../../core/files/picked_attachment.dart';
import '../../../../core/files/viewable_file.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/project.dart';

/// مرفقات المشروع: الحالية (في التعديل) يمكن إزالتها، والجديدة تُرفع مع
/// الحفظ. الحد 10 ملفات إجمالاً، كل منها حتى 10 ميغابايت.
class ProjectAttachmentsPicker extends StatelessWidget {
  const ProjectAttachmentsPicker({
    super.key,
    required this.existing,
    required this.newFiles,
    required this.maxFiles,
    required this.onAdd,
    required this.onRemoveExisting,
    required this.onRemoveNew,
  });

  /// المرفقات الحالية التي لم تُحذف بعد.
  final List<ProjectAttachment> existing;
  final List<PickedAttachment> newFiles;
  final int maxFiles;
  final VoidCallback onAdd;
  final ValueChanged<ProjectAttachment> onRemoveExisting;
  final ValueChanged<PickedAttachment> onRemoveNew;

  int get total => existing.length + newFiles.length;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(18);
    final full = total >= maxFiles;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // منطقة الإضافة: إطار منقّط بالمظهر، ويتعطّل عند بلوغ الحد.
        Opacity(
          opacity: full ? 0.5 : 1,
          child: Material(
            color: colors.accent.withValues(alpha: 0.08),
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(
                color: colors.accent.withValues(alpha: 0.7),
                width: 1.4,
              ),
            ),
            child: InkWell(
              customBorder: RoundedRectangleBorder(borderRadius: radius),
              onTap: full ? null : onAdd,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    Icon(
                      Icons.cloud_upload_outlined,
                      size: 32,
                      color: colors.primary,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.projectFormAddFiles,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.projectFormFilesHint(maxFiles),
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (total > 0) ...[
          const SizedBox(height: 12),
          for (final attachment in existing)
            _FileRow(
              name: attachment.fileName,
              size: attachment.size,
              kind: ViewableFile(
                name: attachment.fileName,
                url: attachment.fileUrl,
                mimeType: attachment.mimeType,
              ).kind,
              isNew: false,
              onRemove: () => onRemoveExisting(attachment),
            ),
          for (final file in newFiles)
            _FileRow(
              name: file.name,
              size: file.size,
              kind: ViewableFile(name: file.name, url: file.path).kind,
              isNew: true,
              onRemove: () => onRemoveNew(file),
            ),
        ],
      ],
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.name,
    required this.size,
    required this.kind,
    required this.isNew,
    required this.onRemove,
  });

  final String name;
  final int size;
  final FileKind kind;
  final bool isNew;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final icon = switch (kind) {
      FileKind.image => Icons.image_rounded,
      FileKind.video => Icons.videocam_rounded,
      FileKind.pdf => Icons.picture_as_pdf_rounded,
      FileKind.other => Icons.insert_drive_file_rounded,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsetsDirectional.only(start: 10, end: 4),
      decoration: BoxDecoration(
        color: colors.inputBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: colors.accent, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.primaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    [
                      _formatSize(size),
                      if (isNew) l10n.projectFormNewFile,
                    ].join(' · '),
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: Icon(
              Icons.close_rounded,
              size: 20,
              color: colors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes <= 0) {
      return '';
    }
    if (bytes < 1024) {
      return '$bytes B';
    }
    final kb = bytes / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(kb < 10 ? 1 : 0)} KB';
    }
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(mb < 10 ? 1 : 0)} MB';
  }
}
