import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/files/viewable_file.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/archive_document.dart';

IconData fileTypeIcon(ArchiveFileType type) {
  return switch (type) {
    ArchiveFileType.pdf => Icons.picture_as_pdf_rounded,
    ArchiveFileType.image => Icons.image_rounded,
    ArchiveFileType.document => Icons.description_rounded,
    ArchiveFileType.spreadsheet => Icons.table_chart_rounded,
    ArchiveFileType.other => Icons.insert_drive_file_rounded,
  };
}

/// ألوان من tokens الثيم فقط (بلا HEX جديد).
Color fileTypeColor(AppColorTokens colors, ArchiveFileType type) {
  return switch (type) {
    ArchiveFileType.pdf => colors.danger,
    ArchiveFileType.image => colors.info,
    ArchiveFileType.document => colors.primary,
    ArchiveFileType.spreadsheet => colors.success,
    ArchiveFileType.other => colors.secondaryText,
  };
}

/// دائم = info، ساري = success، ينتهي قريباً = warning، منتهٍ = danger.
Color statusColor(AppColorTokens colors, ArchiveStatus status) {
  return switch (status) {
    ArchiveStatus.permanent => colors.info,
    ArchiveStatus.valid => colors.success,
    ArchiveStatus.expiringSoon => colors.warning,
    ArchiveStatus.expired => colors.danger,
  };
}

IconData statusIcon(ArchiveStatus status) {
  return switch (status) {
    ArchiveStatus.permanent => Icons.all_inclusive_rounded,
    ArchiveStatus.valid => Icons.check_circle_rounded,
    ArchiveStatus.expiringSoon => Icons.hourglass_bottom_rounded,
    ArchiveStatus.expired => Icons.error_rounded,
  };
}

String statusLabel(AppLocalizations l10n, ArchiveStatus status) {
  return switch (status) {
    ArchiveStatus.permanent => l10n.archiveStatusPermanent,
    ArchiveStatus.valid => l10n.archiveStatusValid,
    ArchiveStatus.expiringSoon => l10n.archiveStatusExpiringSoon,
    ArchiveStatus.expired => l10n.archiveStatusExpired,
  };
}

/// "متبقي 12 يوم" أو "انتهى منذ 3 أيام"؛ null للدائم أو عند غياب العدد.
String? remainingLabel(AppLocalizations l10n, ArchiveDocument document) {
  final days = document.daysRemaining;
  if (document.isPermanent || days == null) {
    return null;
  }
  return days >= 0 ? l10n.daysLeft(days) : l10n.archiveExpiredAgo(-days);
}

/// تاريخ يوم فقط (بلا وقت).
String formatArchiveDate(BuildContext context, DateTime? date) {
  if (date == null) {
    return '—';
  }
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.yMMMd(locale).format(date);
}

String formatArchiveDateTime(BuildContext context, DateTime? date) {
  if (date == null) {
    return '—';
  }
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.yMMMd(locale).add_jm().format(date);
}

String formatFileSize(int bytes) {
  if (bytes <= 0) {
    return '';
  }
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

/// امتداد الملف بحروف كبيرة (PDF, DOCX) أو فارغ.
String extensionLabel(ArchiveFile file) => file.extension.toUpperCase();

/// الملف كما يُفتح داخل التطبيق: رابط التنزيل على مضيف الـ API نفسه، فيرسل
/// AttachmentFileCache الـ token تلقائياً. الوسيط v يتغيّر مع كل تعديل حتى لا
/// يُعاد الملف القديم من الكاش بعد استبداله.
ViewableFile viewableOf(ArchiveDocument document) {
  final base = getIt<AppConfig>().baseUrl;
  final version = document.updatedAt?.millisecondsSinceEpoch ?? 0;
  return ViewableFile(
    name: document.file.name,
    url: '$base/electronic-archive/documents/${document.id}/download'
        '?v=$version',
    mimeType: document.file.mimeType,
    size: document.file.sizeBytes,
  );
}
