import '../../../../l10n/app_localizations.dart';

/// "الآن" / "منذ 3 ساعات" / "منذ يومين".
String timeAgo(AppLocalizations l10n, DateTime date, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(date);
  if (diff.inHours < 1) {
    return l10n.timeAgoNow;
  }
  if (diff.inDays < 1) {
    return l10n.timeAgoHours(diff.inHours);
  }
  return l10n.timeAgoDays(diff.inDays);
}
