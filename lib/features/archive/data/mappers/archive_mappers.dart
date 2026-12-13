import '../../../projects/domain/entities/project.dart';
import '../../domain/entities/archive_category.dart';
import '../../domain/entities/archive_document.dart';

int _int(Object? raw) {
  if (raw is int) {
    return raw;
  }
  if (raw is num) {
    return raw.toInt();
  }
  return int.tryParse('$raw') ?? 0;
}

int? _intOrNull(Object? raw) {
  if (raw == null) {
    return null;
  }
  if (raw is int) {
    return raw;
  }
  if (raw is num) {
    return raw.toInt();
  }
  return int.tryParse('$raw');
}

bool _bool(Object? raw) => raw == true || raw == 1 || raw == '1';

String? _text(Object? raw) {
  if (raw is! String || raw.trim().isEmpty) {
    return null;
  }
  return raw;
}

/// يوم فقط (yyyy-MM-dd) بلا تحويل منطقة زمنية، فلا ينزاح اليوم عند العرض.
DateTime? _dateOnly(Object? raw) {
  if (raw is! String) {
    return null;
  }
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(raw);
  if (match == null) {
    return null;
  }
  return DateTime(
    int.parse(match.group(1)!),
    int.parse(match.group(2)!),
    int.parse(match.group(3)!),
  );
}

/// لحظة ISO بالتوقيت العالمي تُعرض بتوقيت الجهاز.
DateTime? _dateTime(Object? raw) {
  if (raw is! String || raw.isEmpty) {
    return null;
  }
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) {
    return null;
  }
  return parsed.isUtc ? parsed.toLocal() : parsed;
}

ArchiveFile parseArchiveFile(Object? raw) {
  final json = raw is Map<String, dynamic> ? raw : const <String, dynamic>{};
  return ArchiveFile(
    name: json['original_filename'] as String? ?? '',
    mimeType: json['mime_type'] as String? ?? '',
    sizeBytes: _int(json['size_bytes']),
  );
}

ArchiveCategoryRef? _categoryRef(Object? raw) {
  if (raw is! Map<String, dynamic>) {
    return null;
  }
  return ArchiveCategoryRef(
    id: _int(raw['id']),
    name: raw['name'] as String? ?? '',
  );
}

/// يقرأ مستنداً بتسامح (لا يرمي): أي حقل اختياري قد يغيب أو يكون null.
ArchiveDocument parseArchiveDocument(Map<String, dynamic> json) {
  final isPermanent = _bool(json['is_permanent']);
  final uploader = json['uploaded_by'];
  return ArchiveDocument(
    id: _int(json['id']),
    name: json['name'] as String? ?? '',
    file: parseArchiveFile(json['file']),
    // الحالة يحسبها السيرفر؛ عند غيابها نستنتج أبسط قيمة معقولة.
    status: ArchiveStatus.tryParse(json['status'] as String?) ??
        (isPermanent ? ArchiveStatus.permanent : ArchiveStatus.valid),
    isPermanent: isPermanent,
    category: _categoryRef(json['category']),
    referenceNumber: _text(json['reference_number']),
    issuingAuthority: _text(json['issuing_authority']),
    notes: _text(json['notes']),
    issuedOn: _dateOnly(json['issued_on']),
    expiresOn: _dateOnly(json['expires_on']),
    notifyBeforeDays: _intOrNull(json['notify_before_days']),
    daysRemaining: _intOrNull(json['days_remaining']),
    uploadedBy: uploader is Map<String, dynamic>
        ? ProjectPerson(
            id: _int(uploader['id']),
            name: uploader['name'] as String? ?? '',
          )
        : null,
    createdAt: _dateTime(json['created_at']),
    updatedAt: _dateTime(json['updated_at']),
  );
}

ArchiveTrashedDocument parseArchiveTrashed(Map<String, dynamic> json) {
  return ArchiveTrashedDocument(
    id: _int(json['id']),
    name: json['name'] as String? ?? '',
    file: parseArchiveFile(json['file']),
    isPermanent: _bool(json['is_permanent']),
    daysUntilPurge: _int(json['days_until_purge']),
    category: _categoryRef(json['category']),
    referenceNumber: _text(json['reference_number']),
    issuingAuthority: _text(json['issuing_authority']),
    issuedOn: _dateOnly(json['issued_on']),
    expiresOn: _dateOnly(json['expires_on']),
    deletedAt: _dateTime(json['deleted_at']),
  );
}

ArchiveCategory parseArchiveCategory(Map<String, dynamic> json) {
  return ArchiveCategory(
    id: _int(json['id']),
    name: json['name'] as String? ?? '',
    sortOrder: _intOrNull(json['sort_order']),
    documentsCount: _int(json['documents_count']),
  );
}
