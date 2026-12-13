import 'dart:io';

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../di/injection.dart';
import '../attachment_file_cache.dart';
import '../viewable_file.dart';

/// ينزّل [file] (أو يأخذه من الكاش) مع حلقة تقدم، ثم يبني [builder] بالملف
/// المحلي. عند الفشل يعرض رسالة وزر إعادة محاولة. ألوانه للخلفيات الداكنة
/// لأن العارضات كلها سوداء.
class FileLoader extends StatefulWidget {
  const FileLoader({super.key, required this.file, required this.builder});

  final ViewableFile file;
  final Widget Function(BuildContext context, File file) builder;

  @override
  State<FileLoader> createState() => _FileLoaderState();
}

class _FileLoaderState extends State<FileLoader> {
  final ValueNotifier<double?> _progress = ValueNotifier<double?>(null);
  late Future<File> _future;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _progress.value = null;
    _future = getIt<AttachmentFileCache>().fetch(
      widget.file,
      onProgress: (received, total) {
        if (total > 0 && mounted) {
          _progress.value = received / total;
        }
      },
    );
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<File>(
      future: _future,
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file != null) {
          return widget.builder(context, file);
        }
        if (snapshot.hasError) {
          final l10n = AppLocalizations.of(context)!;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.white70,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.fileOpenFailed,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => setState(_start),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            ),
          );
        }
        return Center(
          child: ValueListenableBuilder<double?>(
            valueListenable: _progress,
            builder: (context, value, child) {
              return CircularProgressIndicator(
                value: value,
                color: Colors.white,
              );
            },
          ),
        );
      },
    );
  }
}
