import 'package:equatable/equatable.dart';

import '../../../projects/domain/entities/project.dart';

/// حالة المستند كما يحسبها السيرفر من التواريخ (لا تُخزَّن عنده).
enum ArchiveStatus {
  permanent('permanent'),
  valid('valid'),
  expiringSoon('expiring_soon'),
  expired('expired');

  const ArchiveStatus(this.apiValue);

  final String apiValue;

  static ArchiveStatus? tryParse(String? value) {
    for (final status in ArchiveStatus.values) {
      if (status.apiValue == value) {
        return status;
      }
    }
    return null;
  }
}

/// تصنيف الملف لأغراض الأيقونة واللون فقط.
enum ArchiveFileType { pdf, image, document, spreadsheet, other }

/// الملف المرفوع مع المستند (الاسم الأصلي ونوعه وحجمه).
class ArchiveFile extends Equatable {
  const ArchiveFile({
    required this.name,
    required this.mimeType,
    required this.sizeBytes,
  });

  final String name;
  final String mimeType;
  final int sizeBytes;

  String get extension {
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) {
      return '';
    }
    return name.substring(dot + 1).toLowerCase();
  }

  ArchiveFileType get type {
    final mime = mimeType.toLowerCase();
    final ext = extension;

    if (mime.startsWith('image/') ||
        const {'png', 'jpg', 'jpeg', 'gif', 'webp', 'bmp', 'heic'}
            .contains(ext)) {
      return ArchiveFileType.image;
    }
    if (mime == 'application/pdf' || ext == 'pdf') {
      return ArchiveFileType.pdf;
    }
    if (mime.contains('spreadsheet') ||
        mime.contains('excel') ||
        mime == 'text/csv' ||
        const {'xls', 'xlsx', 'csv', 'ods'}.contains(ext)) {
      return ArchiveFileType.spreadsheet;
    }
    if (mime.contains('word') ||
        mime.contains('presentation') ||
        mime.contains('powerpoint') ||
        mime == 'text/plain' ||
        mime == 'application/rtf' ||
        const {'doc', 'docx', 'txt', 'rtf', 'odt', 'ppt', 'pptx'}
            .contains(ext)) {
      return ArchiveFileType.document;
    }
    return ArchiveFileType.other;
  }

  @override
  List<Object?> get props => [name, mimeType, sizeBytes];
}

/// تصنيف المستند كما يرد داخله ({id, name}).
class ArchiveCategoryRef extends Equatable {
  const ArchiveCategoryRef({required this.id, required this.name});

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

class ArchiveDocument extends Equatable {
  const ArchiveDocument({
    required this.id,
    required this.name,
    required this.file,
    required this.status,
    required this.isPermanent,
    this.category,
    this.referenceNumber,
    this.issuingAuthority,
    this.notes,
    this.issuedOn,
    this.expiresOn,
    this.notifyBeforeDays,
    this.daysRemaining,
    this.uploadedBy,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String name;
  final ArchiveFile file;
  final ArchiveStatus status;
  final bool isPermanent;
  final ArchiveCategoryRef? category;
  final String? referenceNumber;
  final String? issuingAuthority;
  final String? notes;

  /// تواريخ بلا وقت (يوم فقط) كما يعيدها الـ API.
  final DateTime? issuedOn;
  final DateTime? expiresOn;
  final int? notifyBeforeDays;

  /// موجب قبل يوم الانتهاء، 0 فيه، سالب بعده، null للدائم.
  final int? daysRemaining;
  final ProjectPerson? uploadedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
        id,
        name,
        file,
        status,
        isPermanent,
        category,
        referenceNumber,
        issuingAuthority,
        notes,
        issuedOn,
        expiresOn,
        notifyBeforeDays,
        daysRemaining,
        uploadedBy,
        createdAt,
        updatedAt,
      ];
}

/// مستند في سلة المحذوفات (يُحفظ 30 يوماً ثم يُحذف نهائياً).
class ArchiveTrashedDocument extends Equatable {
  const ArchiveTrashedDocument({
    required this.id,
    required this.name,
    required this.file,
    required this.isPermanent,
    required this.daysUntilPurge,
    this.category,
    this.referenceNumber,
    this.issuingAuthority,
    this.issuedOn,
    this.expiresOn,
    this.deletedAt,
  });

  final int id;
  final String name;
  final ArchiveFile file;
  final bool isPermanent;
  final int daysUntilPurge;
  final ArchiveCategoryRef? category;
  final String? referenceNumber;
  final String? issuingAuthority;
  final DateTime? issuedOn;
  final DateTime? expiresOn;
  final DateTime? deletedAt;

  @override
  List<Object?> get props => [
        id,
        name,
        file,
        isPermanent,
        daysUntilPurge,
        category,
        referenceNumber,
        issuingAuthority,
        issuedOn,
        expiresOn,
        deletedAt,
      ];
}

/// ما يُرسل عند إضافة مستند أو تعديله. [filePath] إجباري عند الإضافة، وعند
/// التعديل يعني استبدال الملف إن وُجد.
class ArchiveDocumentDraft extends Equatable {
  const ArchiveDocumentDraft({
    required this.name,
    this.categoryId,
    this.referenceNumber = '',
    this.issuingAuthority = '',
    this.notes = '',
    this.issuedOn,
    this.isPermanent = false,
    this.expiresOn,
    this.notifyBeforeDays,
    this.filePath,
    this.fileName,
  });

  final String name;
  final int? categoryId;
  final String referenceNumber;
  final String issuingAuthority;
  final String notes;
  final DateTime? issuedOn;
  final bool isPermanent;
  final DateTime? expiresOn;
  final int? notifyBeforeDays;
  final String? filePath;
  final String? fileName;

  @override
  List<Object?> get props => [
        name,
        categoryId,
        referenceNumber,
        issuingAuthority,
        notes,
        issuedOn,
        isPermanent,
        expiresOn,
        notifyBeforeDays,
        filePath,
        fileName,
      ];
}
