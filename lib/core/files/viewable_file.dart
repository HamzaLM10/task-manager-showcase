import 'package:equatable/equatable.dart';

/// نوع الملف من ناحية طريقة عرضه داخل التطبيق.
enum FileKind { image, video, pdf, other }

/// وصف ملف يمكن فتحه داخل التطبيق، مستقل عن مصدره (مرفق مشروع، مرفق تعليق...).
class ViewableFile extends Equatable {
  const ViewableFile({
    required this.name,
    required this.url,
    this.mimeType,
    this.size = 0,
  });

  final String name;
  final String url;
  final String? mimeType;

  /// الحجم بالبايت (0 إن لم يُعرف).
  final int size;

  static const _imageExtensions = {
    'png',
    'jpg',
    'jpeg',
    'gif',
    'webp',
    'bmp',
    'heic',
  };
  static const _videoExtensions = {'mp4', 'mov', 'm4v', 'webm', '3gp', 'mkv'};

  String get _extension {
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) {
      return '';
    }
    return name.substring(dot + 1).toLowerCase();
  }

  /// نعتمد على الـ mime أولاً، ثم على امتداد الاسم إن غاب الـ mime.
  FileKind get kind {
    final mime = (mimeType ?? '').toLowerCase();
    final extension = _extension;

    if (mime.startsWith('image/') || _imageExtensions.contains(extension)) {
      return FileKind.image;
    }
    if (mime.startsWith('video/') || _videoExtensions.contains(extension)) {
      return FileKind.video;
    }
    if (mime == 'application/pdf' || extension == 'pdf') {
      return FileKind.pdf;
    }
    return FileKind.other;
  }

  @override
  List<Object?> get props => [name, url, mimeType, size];
}
