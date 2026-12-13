import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/ticket_filter.dart';
import '../../domain/entities/ticket_request.dart';

/// ألوان وأيقونة ونص شارة الحالة. اللون من tokens الثيم (لا HEX).
/// المعلّق بلون الخطر لأن المدير مطالب بقرار (كما في التصميم)، والمرفوض
/// رمادي هادئ.
class TicketStatusStyle {
  const TicketStatusStyle({
    required this.label,
    required this.icon,
    required this.foreground,
  });

  final String label;
  final IconData icon;
  final Color foreground;

  Color get background => foreground.withValues(alpha: 0.14);
}

TicketStatusStyle ticketStatusStyle(
  AppLocalizations l10n,
  AppColorTokens colors,
  TicketStatus status,
) {
  return switch (status) {
    TicketStatus.pending => TicketStatusStyle(
        label: l10n.ticketStatusPending,
        icon: Icons.schedule_rounded,
        foreground: colors.danger,
      ),
    TicketStatus.approved => TicketStatusStyle(
        label: l10n.ticketStatusApproved,
        icon: Icons.check_circle_outline_rounded,
        foreground: colors.success,
      ),
    TicketStatus.rejected => TicketStatusStyle(
        label: l10n.ticketStatusRejected,
        icon: Icons.cancel_outlined,
        foreground: colors.secondaryText,
      ),
    TicketStatus.inProgress => TicketStatusStyle(
        label: l10n.ticketStatusInProgress,
        icon: Icons.autorenew_rounded,
        foreground: colors.info,
      ),
    TicketStatus.completed => TicketStatusStyle(
        label: l10n.ticketStatusCompleted,
        icon: Icons.task_alt_rounded,
        foreground: colors.primary,
      ),
    TicketStatus.unknown => TicketStatusStyle(
        label: l10n.ticketStatusUnknown,
        icon: Icons.help_outline_rounded,
        foreground: colors.secondaryText,
      ),
  };
}

String ticketTabLabel(AppLocalizations l10n, TicketTab tab) {
  return switch (tab) {
    TicketTab.all => l10n.filterAll,
    TicketTab.pending => l10n.ticketTabPending,
    TicketTab.accepted => l10n.ticketTabAccepted,
    TicketTab.rejected => l10n.ticketTabRejected,
  };
}

IconData ticketTabIcon(TicketTab tab) {
  return switch (tab) {
    TicketTab.all => Icons.grid_view_rounded,
    TicketTab.pending => Icons.schedule_rounded,
    TicketTab.accepted => Icons.check_circle_outline_rounded,
    TicketTab.rejected => Icons.close_rounded,
  };
}

/// تاريخ مثل "01 Dec 2026" بلغة التطبيق. فارغ إن لم يوجد تاريخ.
String ticketDateLabel(BuildContext context, DateTime? date) {
  if (date == null) {
    return '';
  }
  final locale = Localizations.localeOf(context).toString();
  return DateFormat('dd MMM yyyy', locale).format(date);
}

/// تاريخ ووقت مثل "Dec 1, 2026 9:41 AM" بلغة التطبيق.
String ticketDateTimeLabel(BuildContext context, DateTime? date) {
  if (date == null) {
    return '';
  }
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.yMMMd(locale).add_jm().format(date);
}

/// نوع الطلب لاختيار الأيقونة. الـ API لا يعيد نوعاً للطلب (عنوان ووصف
/// حرّان فقط)، فنستنتجه من كلمات العنوان؛ وغير المعروف يأخذ أيقونة عامة.
enum TicketKind { leave, permissions, edit, money, generic }

const List<String> _leaveWords = [
  'إجازة',
  'اجازة',
  'أجازة',
  'عطلة',
  'مغادرة',
  'leave',
  'vacation',
  'time off',
  'day off',
];
const List<String> _permissionWords = [
  'صلاحي',
  'صلاحيات',
  'تصريح',
  'permission',
  'access',
  'privilege',
];
const List<String> _editWords = [
  'تعديل',
  'تغيير',
  'تحديث',
  'مشروع',
  'مهمة',
  'edit',
  'change',
  'update',
  'project',
  'task',
];
const List<String> _moneyWords = [
  'سلفة',
  'راتب',
  'مكافأة',
  'تعويض',
  'salary',
  'advance',
  'bonus',
  'payment',
];

TicketKind detectTicketKind(TicketRequest ticket) {
  final text = ticket.title.toLowerCase();
  bool has(List<String> words) => words.any(text.contains);

  if (has(_leaveWords)) {
    return TicketKind.leave;
  }
  if (has(_permissionWords)) {
    return TicketKind.permissions;
  }
  if (has(_editWords)) {
    return TicketKind.edit;
  }
  if (has(_moneyWords)) {
    return TicketKind.money;
  }
  return TicketKind.generic;
}

/// دائرة أيقونة النوع بتدرّج بيج دافئ كما في التصميم.
class TicketKindIcon extends StatelessWidget {
  const TicketKindIcon({super.key, required this.kind, this.size = 68});

  final TicketKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconSize = size * 0.5;
    final badgeSize = size * 0.26;

    Widget glyph() {
      switch (kind) {
        case TicketKind.leave:
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.calendar_month_rounded,
                size: iconSize,
                color: colors.primary,
              ),
              PositionedDirectional(
                end: -badgeSize * 0.35,
                bottom: -badgeSize * 0.3,
                child: Container(
                  width: badgeSize + 4,
                  height: badgeSize + 4,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.schedule_rounded,
                    size: badgeSize,
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          );
        case TicketKind.permissions:
          return Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.shield_rounded, size: iconSize + 4, color: colors.primary),
              Padding(
                padding: EdgeInsets.only(bottom: size * 0.02),
                child: Icon(
                  Icons.star_rounded,
                  size: badgeSize,
                  color: colors.background,
                ),
              ),
            ],
          );
        case TicketKind.edit:
          return Icon(
            Icons.edit_note_rounded,
            size: iconSize + 6,
            color: colors.primary,
          );
        case TicketKind.money:
          return Icon(
            Icons.payments_rounded,
            size: iconSize,
            color: colors.primary,
          );
        case TicketKind.generic:
          return Icon(
            Icons.inbox_rounded,
            size: iconSize,
            color: colors.primary,
          );
      }
    }

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.surfaceElevated.withValues(alpha: isDark ? 0.9 : 0.55),
            colors.accent.withValues(alpha: isDark ? 0.35 : 0.32),
          ],
        ),
        border: Border.all(color: colors.background, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: glyph(),
    );
  }
}

/// شارة الحالة: حبة بخلفية شفافة ولون النص نفسه مع أيقونة.
class TicketStatusBadge extends StatelessWidget {
  const TicketStatusBadge({super.key, required this.status, this.large = false});

  final TicketStatus status;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = ticketStatusStyle(l10n, context.colors, status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 14 : 12,
        vertical: large ? 8 : 6,
      ),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            style.label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: style.foreground,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(width: 6),
          Icon(style.icon, size: large ? 20 : 18, color: style.foreground),
        ],
      ),
    );
  }
}
