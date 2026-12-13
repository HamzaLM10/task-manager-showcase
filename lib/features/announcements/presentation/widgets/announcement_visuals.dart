import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/announcement.dart';

IconData audienceIcon(AnnouncementAudience audience) {
  return switch (audience) {
    AnnouncementAudience.allEmployees => Icons.groups_rounded,
    AnnouncementAudience.selectedEmployees => Icons.group_rounded,
  };
}

/// نص الفئة المستهدفة مع العدد: "كل الموظفين (12)" أو "5 موظفين".
String audienceLabel(AppLocalizations l10n, Announcement announcement) {
  return switch (announcement.audience) {
    AnnouncementAudience.allEmployees =>
      '${l10n.announcementAudienceAll} (${announcement.recipientCount})',
    AnnouncementAudience.selectedEmployees =>
      l10n.announcementRecipientsCount(announcement.recipientCount),
  };
}

/// "Dec 1, 2026, 12:12 PM" بلغة التطبيق، أو "—" إن غاب التاريخ.
String formatAnnouncementDate(BuildContext context, DateTime? date) {
  if (date == null) {
    return '—';
  }
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.yMMMd(locale).add_jm().format(date);
}
