import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/files/viewable_file.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/shared_document.dart';

IconData categoryIcon(SharedDocumentCategory category) {
  return switch (category) {
    SharedDocumentCategory.pdf => Icons.picture_as_pdf_rounded,
    SharedDocumentCategory.image => Icons.image_rounded,
    SharedDocumentCategory.document => Icons.description_rounded,
    SharedDocumentCategory.spreadsheet => Icons.table_chart_rounded,
    SharedDocumentCategory.other => Icons.insert_drive_file_rounded,
  };
}

/// ألوان من tokens الثيم فقط (بلا HEX جديد).
Color categoryColor(AppColorTokens colors, SharedDocumentCategory category) {
  return switch (category) {
    SharedDocumentCategory.pdf => colors.danger,
    SharedDocumentCategory.image => colors.info,
    SharedDocumentCategory.document => colors.primary,
    SharedDocumentCategory.spreadsheet => colors.success,
    SharedDocumentCategory.other => colors.secondaryText,
  };
}

String categoryLabel(AppLocalizations l10n, SharedDocumentCategory category) {
  return switch (category) {
    SharedDocumentCategory.pdf => l10n.sharedCategoryPdf,
    SharedDocumentCategory.image => l10n.sharedCategoryImage,
    SharedDocumentCategory.document => l10n.sharedCategoryDocument,
    SharedDocumentCategory.spreadsheet => l10n.sharedCategorySpreadsheet,
    SharedDocumentCategory.other => l10n.sharedCategoryOther,
  };
}

IconData audienceIcon(SharedDocumentAudience audience) {
  return switch (audience) {
    SharedDocumentAudience.all => Icons.groups_rounded,
    SharedDocumentAudience.selected => Icons.group_rounded,
  };
}

/// "كل الموظفين" (الـ API لا يعيد عددهم) أو "5 موظفين".
String audienceLabel(AppLocalizations l10n, SharedDocument document) {
  return switch (document.audience) {
    SharedDocumentAudience.all => l10n.announcementAudienceAll,
    SharedDocumentAudience.selected =>
      l10n.announcementRecipientsCount(document.recipients.length),
  };
}

String formatDocumentDate(BuildContext context, DateTime? date) {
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

/// الملف كما يُفتح داخل التطبيق: رابط التنزيل على مضيف الـ API نفسه، فيرسل
/// AttachmentFileCache الـ token تلقائياً.
ViewableFile viewableOf(SharedDocument document) {
  final base = getIt<AppConfig>().baseUrl;
  return ViewableFile(
    name: document.fileName,
    url: '$base/shared-documents/${document.id}/download',
    mimeType: document.mimeType,
    size: document.sizeBytes,
  );
}
