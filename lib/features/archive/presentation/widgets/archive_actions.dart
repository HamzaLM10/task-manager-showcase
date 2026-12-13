import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/files/attachment_file_cache.dart';
import '../../../../core/files/viewable_file.dart';
import '../../../../l10n/app_localizations.dart';

/// ينزّل الملف (مرة واحدة ثم من الكاش المؤقت) ويفتحه بتطبيق من الجهاز، ومنه
/// يستطيع المستخدم حفظه أو مشاركته. يختلف عن openAttachment الذي يعرض الصور
/// وPDF داخل التطبيق.
Future<void> downloadArchiveFile(
  BuildContext context,
  ViewableFile file,
) async {
  final l10n = AppLocalizations.of(context)!;
  final navigator = Navigator.of(context, rootNavigator: true);
  final messenger = ScaffoldMessenger.of(context);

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
