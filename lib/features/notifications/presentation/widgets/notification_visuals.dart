import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/app_notification.dart';

/// درجات الباستيل مطابقة لتصميم صفحة الإشعارات (دائرة فاتحة وأيقونة أغمق من
/// نفس اللون). هذه الدرجات ليست ضمن ألوان الثيم الدلالية، لذلك هي استثناء
/// مقصود محصور في هذا الملف. في الوضع الداكن تُشتق الخلفية من لون الأيقونة
/// بشفافية، وتُفتَّح الأيقونة قليلاً.
class _Tone {
  const _Tone(this.background, this.foreground);

  final Color background;
  final Color foreground;
}

const _beige = _Tone(Color(0xFFE6D3BD), Color(0xFF4A2E1F));
const _peach = _Tone(Color(0xFFF7D3A6), Color(0xFF7A4A22));
const _taupe = _Tone(Color(0xFFBFA793), Color(0xFF3D2618));
const _olive = _Tone(Color(0xFFD8DDB5), Color(0xFF4F6B2E));
const _rose = _Tone(Color(0xFFF9D3C0), Color(0xFFD2513F));
const _lilac = _Tone(Color(0xFFD9C7E6), Color(0xFF6B4A8C));
const _amber = _Tone(Color(0xFFF5E0B0), Color(0xFF9A6A12));

/// أيقونة النوع وألوانه (خلفية الدائرة ولون الأيقونة).
({IconData icon, Color background, Color foreground}) notificationVisual(
  NotificationKind kind, {
  required bool isDark,
}) {
  final (icon, tone) = switch (kind) {
    NotificationKind.taskCompleted => (Icons.check_circle_rounded, _beige),
    NotificationKind.taskAssigned => (Icons.check_rounded, _olive),
    NotificationKind.taskCreated => (Icons.add_task_rounded, _olive),
    NotificationKind.taskUpdated => (Icons.edit_note_rounded, _amber),
    NotificationKind.taskDeleted => (Icons.delete_rounded, _rose),
    NotificationKind.projectCreated => (Icons.create_new_folder_rounded, _taupe),
    NotificationKind.projectUpdated => (Icons.article_rounded, _taupe),
    NotificationKind.projectDeleted => (Icons.folder_delete_rounded, _rose),
    NotificationKind.comment => (Icons.chat_bubble_rounded, _lilac),
    NotificationKind.member => (Icons.groups_rounded, _peach),
    NotificationKind.ticket => (Icons.confirmation_number_rounded, _amber),
    NotificationKind.announcement => (Icons.campaign_rounded, _peach),
    NotificationKind.workReport => (Icons.summarize_rounded, _olive),
    NotificationKind.generic => (Icons.notifications_rounded, _beige),
  };

  if (!isDark) {
    return (
      icon: icon,
      background: tone.background,
      foreground: tone.foreground,
    );
  }
  final lifted = Color.lerp(tone.foreground, Colors.white, 0.35)!;
  return (
    icon: icon,
    background: tone.foreground.withValues(alpha: 0.24),
    foreground: lifted,
  );
}

/// العنوان المترجم حسب النوع. للنوع generic نفضّل عنوان السيرفر إن وُجد.
String notificationTitle(AppLocalizations l10n, AppNotification item) {
  return switch (item.kind) {
    NotificationKind.taskCompleted => l10n.notifTitleTaskCompleted,
    NotificationKind.taskAssigned => l10n.notifTitleTaskAssigned,
    NotificationKind.taskCreated => l10n.notifTitleTaskCreated,
    NotificationKind.taskUpdated => l10n.notifTitleTaskUpdated,
    NotificationKind.taskDeleted => l10n.notifTitleTaskDeleted,
    NotificationKind.projectCreated => l10n.notifTitleProjectCreated,
    NotificationKind.projectUpdated => l10n.notifTitleProjectUpdated,
    NotificationKind.projectDeleted => l10n.notifTitleProjectDeleted,
    NotificationKind.comment => l10n.notifTitleComment,
    NotificationKind.member => l10n.notifTitleMember,
    NotificationKind.ticket => l10n.notifTitleTicket,
    NotificationKind.announcement => l10n.notifTitleAnnouncement,
    NotificationKind.workReport => l10n.notifTitleWorkReport,
    NotificationKind.generic => item.title ?? l10n.notifTitleGeneric,
  };
}

/// "الآن" / "منذ 5 دقائق" / "منذ 3 ساعات" / "منذ يومين"، وبعد أسبوع التاريخ.
String notificationTimeLabel(
  BuildContext context,
  AppLocalizations l10n,
  DateTime? date,
) {
  if (date == null) {
    return '';
  }
  final diff = DateTime.now().difference(date);
  if (diff.inMinutes < 1) {
    return l10n.timeAgoNow;
  }
  if (diff.inHours < 1) {
    return l10n.timeAgoMinutes(diff.inMinutes);
  }
  if (diff.inDays < 1) {
    return l10n.timeAgoHours(diff.inHours);
  }
  if (diff.inDays < 7) {
    return l10n.timeAgoDays(diff.inDays);
  }
  return DateFormat.MMMd(Localizations.localeOf(context).toString())
      .format(date);
}
