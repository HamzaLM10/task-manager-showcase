import '../../../projects/domain/entities/project.dart';
import '../../domain/entities/shared_document.dart';

DateTime? _date(Object? raw) {
  if (raw is! String || raw.isEmpty) {
    return null;
  }
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) {
    return null;
  }
  // ISO بالتوقيت العالمي: نعرضه بتوقيت الجهاز.
  return parsed.isUtc ? parsed.toLocal() : parsed;
}

int _int(Object? raw) {
  if (raw is int) {
    return raw;
  }
  if (raw is num) {
    return raw.toInt();
  }
  return int.tryParse('$raw') ?? 0;
}

/// يقرأ مستنداً بتسامح (لا يرمي): selected_recipients قد تغيب أو تكون null.
SharedDocument parseSharedDocument(Map<String, dynamic> json) {
  final rawRecipients = json['selected_recipients'];
  final recipients = <ProjectPerson>[
    if (rawRecipients is List)
      for (final item in rawRecipients)
        if (item is Map<String, dynamic>)
          ProjectPerson(
            id: _int(item['id']),
            name: item['name'] as String? ?? '',
          ),
  ];
  final description = json['description'] as String?;
  return SharedDocument(
    id: _int(json['id']),
    title: json['title'] as String? ?? '',
    description: description == null || description.trim().isEmpty
        ? null
        : description,
    fileName: json['original_filename'] as String? ?? '',
    mimeType: json['mime_type'] as String? ?? '',
    sizeBytes: _int(json['size_bytes']),
    audience: SharedDocumentAudience.fromApi(json['audience'] as String?),
    recipients: recipients,
    publishedAt: _date(json['published_at']),
    updatedAt: _date(json['updated_at']),
  );
}
