import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';

import '../../l10n/app_localizations.dart';
import '../di/injection.dart';
import 'attachment_file_cache.dart';
import 'viewable_file.dart';
import 'viewers/image_viewer_page.dart';
import 'viewers/pdf_viewer_page.dart';
import 'viewers/video_viewer_page.dart';

/// يفتح ملفاً داخل التطبيق بحسب نوعه: الصور في عارض بتمرير وتكبير، والفيديو
/// في مشغّل، وPDF في عارض. أي نوع آخر (Word، zip...) لا يمكن عرضه داخل
/// التطبيق، فيُنزَّل ويُفتح بتطبيق من الجهاز.
///
/// [gallery] قائمة الملفات المجاورة؛ تُستعمل للتمرير بين الصور فقط.
Future<void> openAttachment(
  BuildContext context,
  ViewableFile file, {
  List<ViewableFile> gallery = const [],
}) async {
  switch (file.kind) {
    case FileKind.image:
      final images = [
        for (final item in gallery)
          if (item.kind == FileKind.image) item,
      ];
      final index = images.indexOf(file);
      await _push(
        context,
        index < 0
            ? ImageViewerPage(images: [file], initialIndex: 0)
            : ImageViewerPage(images: images, initialIndex: index),
      );
    case FileKind.video:
      await _push(context, VideoViewerPage(video: file));
    case FileKind.pdf:
      await _push(context, PdfViewerPage(pdf: file));
    case FileKind.other:
      await _openExternally(context, file);
  }
}

Future<void> _push(BuildContext context, Widget page) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => page),
  );
}

Future<void> _openExternally(BuildContext context, ViewableFile file) async {
  final l10n = AppLocalizations.of(context)!;
  final navigator = Navigator.of(context, rootNavigator: true);
  final messenger = ScaffoldMessenger.of(context);

  // حوار تحميل بسيط ريثما ينزل الملف.
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(child: CircularProgressIndicator()),
    ),
  );

  String? error;
  try {
    final local = await getIt<AttachmentFileCache>().fetch(file);
    final result = await OpenFilex.open(local.path);
    if (result.type == ResultType.noAppToOpen) {
      error = l10n.fileNoApp;
    } else if (result.type != ResultType.done) {
      error = l10n.fileOpenFailed;
    }
  } catch (_) {
    error = l10n.fileOpenFailed;
  }

  navigator.pop();
  if (error != null) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error)));
  }
}
