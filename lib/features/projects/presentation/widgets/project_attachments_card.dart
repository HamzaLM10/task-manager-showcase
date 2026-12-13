import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/error/failure_l10n.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/files/attachment_opener.dart';
import '../../../../core/files/image_thumbnail.dart';
import '../../../../core/files/viewable_file.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/project.dart';
import 'project_section_card.dart';

extension on ProjectAttachment {
  ViewableFile get viewable => ViewableFile(
        name: fileName,
        url: fileUrl,
        mimeType: mimeType,
        size: size,
      );
}

/// تبويب الوسائط: الصور والفيديو في شبكة، والملفات الأخرى في قائمة. الضغط
/// على أي منها يفتحه داخل التطبيق، والضغط المطوّل ينسخ رابطه.
class ProjectAttachmentsCard extends StatelessWidget {
  const ProjectAttachmentsCard({
    super.key,
    required this.attachments,
    required this.failure,
    required this.onRetry,
  });

  /// null = قيد التحميل (إن لم يكن [failure] موجوداً).
  final List<ProjectAttachment>? attachments;
  final Failure? failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final items = attachments;

    if (items == null && failure != null) {
      return ProjectSectionCard(
        title: l10n.projectAttachmentsTitle,
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: colors.danger, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                failure!.localized(l10n),
                style:
                    textTheme.bodySmall?.copyWith(color: colors.secondaryText),
              ),
            ),
            TextButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      );
    }

    if (items == null) {
      return ProjectSectionCard(
        title: l10n.projectAttachmentsTitle,
        child: const SkeletonPulse(
          child: Row(
            children: [
              Expanded(child: SkeletonBox(height: 96, radius: 14)),
              SizedBox(width: 8),
              Expanded(child: SkeletonBox(height: 96, radius: 14)),
              SizedBox(width: 8),
              Expanded(child: SkeletonBox(height: 96, radius: 14)),
            ],
          ),
        ),
      );
    }

    if (items.isEmpty) {
      return ProjectSectionCard(
        title: l10n.projectAttachmentsTitle,
        child: Text(
          l10n.projectNoAttachments,
          style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
        ),
      );
    }

    final media = <ProjectAttachment>[];
    final files = <ProjectAttachment>[];
    for (final item in items) {
      final kind = item.viewable.kind;
      if (kind == FileKind.image || kind == FileKind.video) {
        media.add(item);
      } else {
        files.add(item);
      }
    }
    final gallery = [for (final item in media) item.viewable];

    return Column(
      children: [
        if (media.isNotEmpty)
          ProjectSectionCard(
            title: l10n.projectMediaTitle,
            count: media.length,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: media.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                return _MediaTile(
                  file: media[index].viewable,
                  gallery: gallery,
                );
              },
            ),
          ),
        if (media.isNotEmpty && files.isNotEmpty)
          const SizedBox(height: AppSpacing.card),
        if (files.isNotEmpty)
          ProjectSectionCard(
            title: l10n.projectFilesTitle,
            count: files.length,
            child: Column(
              children: [
                for (var i = 0; i < files.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _FileTile(file: files[i].viewable),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

Future<void> _copyLink(BuildContext context, ViewableFile file) async {
  final message = AppLocalizations.of(context)!.linkCopied;
  await Clipboard.setData(ClipboardData(text: file.url));
  if (context.mounted) {
    showMessage(context, message);
  }
}

/// مربع وسائط: الصورة تُعرض مصغّرة من الملف المنزَّل، والفيديو بأيقونة تشغيل.
class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.file, required this.gallery});

  final ViewableFile file;
  final List<ViewableFile> gallery;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.small + 4);
    final isVideo = file.kind == FileKind.video;

    return Material(
      color: colors.inputBackground,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openAttachment(context, file, gallery: gallery),
        onLongPress: () => _copyLink(context, file),
        child: isVideo
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: colors.surfaceElevated),
                  Center(
                    child: Icon(
                      Icons.play_circle_fill_rounded,
                      size: 38,
                      color: colors.primary,
                    ),
                  ),
                ],
              )
            : ImageThumbnail(file: file),
      ),
    );
  }
}

class _FileTile extends StatelessWidget {
  const _FileTile({required this.file});

  final ViewableFile file;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppRadius.small + 4);

    return Material(
      color: colors.inputBackground,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(borderRadius: radius),
        onTap: () => openAttachment(context, file),
        onLongPress: () => _copyLink(context, file),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(AppRadius.small),
                ),
                child: Icon(_iconFor(file), color: colors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primaryText,
                      ),
                    ),
                    Text(
                      _formatSize(file.size),
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: colors.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _iconFor(ViewableFile file) {
  final mime = (file.mimeType ?? '').toLowerCase();
  final name = file.name.toLowerCase();

  if (file.kind == FileKind.pdf) {
    return Icons.picture_as_pdf_rounded;
  }
  if (mime.startsWith('audio/')) {
    return Icons.audiotrack_rounded;
  }
  if (name.endsWith('.zip') || name.endsWith('.rar') || name.endsWith('.7z')) {
    return Icons.folder_zip_rounded;
  }
  if (name.endsWith('.xls') || name.endsWith('.xlsx') || name.endsWith('.csv')) {
    return Icons.table_chart_rounded;
  }
  if (name.endsWith('.doc') ||
      name.endsWith('.docx') ||
      name.endsWith('.txt')) {
    return Icons.description_rounded;
  }
  return Icons.insert_drive_file_rounded;
}

String _formatSize(int bytes) {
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
