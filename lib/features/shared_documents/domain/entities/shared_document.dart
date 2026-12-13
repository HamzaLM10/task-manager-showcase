import 'package:equatable/equatable.dart';

import '../../../projects/domain/entities/project.dart';

/// فئة المستلمين كما يعرّفها الـ API (audience).
enum SharedDocumentAudience {
  all('all'),
  selected('selected');

  const SharedDocumentAudience(this.apiValue);

  final String apiValue;

  static SharedDocumentAudience fromApi(String? value) {
    return value == 'selected'
        ? SharedDocumentAudience.selected
        : SharedDocumentAudience.all;
  }
}

/// تصنيف الملف لأغراض الأيقونة والفلترة المحلية (نفس تصنيفات الـ API).
enum SharedDocumentCategory { pdf, image, document, spreadsheet, other }

class SharedDocument extends Equatable {
  const SharedDocument({
    required this.id,
    required this.title,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.audience,
    this.description,
    this.recipients = const [],
    this.publishedAt,
    this.updatedAt,
  });

  final int id;
  final String title;
  final String? description;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final SharedDocumentAudience audience;

  /// المستلمون المحددون (فارغة عند audience = all).
  final List<ProjectPerson> recipients;
  final DateTime? publishedAt;
  final DateTime? updatedAt;

  SharedDocumentCategory get category {
    final mime = mimeType.toLowerCase();
    final dot = fileName.lastIndexOf('.');
    final ext = dot < 0 || dot == fileName.length - 1
        ? ''
        : fileName.substring(dot + 1).toLowerCase();

    if (mime.startsWith('image/') ||
        const {'png', 'jpg', 'jpeg', 'gif', 'webp', 'bmp', 'heic'}
            .contains(ext)) {
      return SharedDocumentCategory.image;
    }
    if (mime == 'application/pdf' || ext == 'pdf') {
      return SharedDocumentCategory.pdf;
    }
    if (mime.contains('spreadsheet') ||
        mime.contains('excel') ||
        mime == 'text/csv' ||
        const {'xls', 'xlsx', 'csv', 'ods'}.contains(ext)) {
      return SharedDocumentCategory.spreadsheet;
    }
    if (mime.contains('word') ||
        mime.contains('presentation') ||
        mime.contains('powerpoint') ||
        mime == 'text/plain' ||
        mime == 'application/rtf' ||
        const {'doc', 'docx', 'txt', 'rtf', 'odt', 'ppt', 'pptx'}
            .contains(ext)) {
      return SharedDocumentCategory.document;
    }
    return SharedDocumentCategory.other;
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        fileName,
        mimeType,
        sizeBytes,
        audience,
        recipients,
        publishedAt,
        updatedAt,
      ];
}

/// ما يُرسل عند رفع مستند جديد. [employeeIds] مع selected فقط.
class SharedDocumentDraft extends Equatable {
  const SharedDocumentDraft({
    required this.title,
    required this.audience,
    this.description = '',
    this.filePath,
    this.fileName,
    this.employeeIds = const [],
  });

  final String title;
  final String description;
  final SharedDocumentAudience audience;

  /// الملف إجباري عند الإنشاء ويُهمل عند التعديل.
  final String? filePath;
  final String? fileName;
  final List<int> employeeIds;

  @override
  List<Object?> get props =>
      [title, description, audience, filePath, fileName, employeeIds];
}
