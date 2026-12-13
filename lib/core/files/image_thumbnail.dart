import 'dart:io' show File;

import 'package:flutter/material.dart';

import '../di/injection.dart';
import '../theme/app_colors.dart';
import '../widgets/state_views.dart';
import 'attachment_file_cache.dart';
import 'viewable_file.dart';

/// صورة مصغّرة لملف صورة: تُنزَّل عبر الكاش (بالـ token عند الحاجة) ثم
/// تُعرض من الجهاز بحجم مخفّض لتوفير الذاكرة.
class ImageThumbnail extends StatefulWidget {
  const ImageThumbnail({super.key, required this.file, this.cacheWidth = 360});

  final ViewableFile file;
  final int cacheWidth;

  @override
  State<ImageThumbnail> createState() => _ImageThumbnailState();
}

class _ImageThumbnailState extends State<ImageThumbnail> {
  late final Future<File> _future;

  @override
  void initState() {
    super.initState();
    _future = getIt<AttachmentFileCache>().fetch(widget.file);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final broken = Center(
      child: Icon(Icons.broken_image_rounded, color: colors.secondaryText),
    );

    return FutureBuilder<File>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return broken;
        }
        final file = snapshot.data;
        if (file == null) {
          return const SkeletonPulse(child: SkeletonBox(height: 400));
        }
        return Image.file(
          file,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          cacheWidth: widget.cacheWidth,
          errorBuilder: (context, error, stackTrace) => broken,
        );
      },
    );
  }
}
