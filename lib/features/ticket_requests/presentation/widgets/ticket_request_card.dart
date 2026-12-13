import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/ticket_request.dart';
import 'ticket_buttons.dart';
import 'ticket_visuals.dart';

/// بطاقة طلب موظف كما في التصميم: التاريخ وشارة الحالة بالأعلى، العنوان
/// والوصف مع دائرة النوع، ثم فاصل وتذييل فيه أزرار القرار (للمعلّق) أو
/// "عرض التفاصيل"، وبجانبه من أُسند إليهم الطلب.
class TicketRequestCard extends StatelessWidget {
  const TicketRequestCard({
    super.key,
    required this.ticket,
    required this.canDecide,
    required this.busy,
    required this.onOpen,
    required this.onApprove,
    required this.onReject,
  });

  final TicketRequest ticket;

  /// المدير يستطيع اتخاذ قرار (الكتابة مسموحة).
  final bool canDecide;

  /// قرار قيد التنفيذ على هذا الطلب.
  final bool busy;
  final VoidCallback onOpen;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(26),
      side: BorderSide(
        color: ticket.isPending
            ? colors.accent.withValues(alpha: 0.6)
            : colors.border,
      ),
    );
    final dateText = ticketDateLabel(context, ticket.createdAt);
    final showDecision = ticket.isPending && canDecide;

    return Material(
      color: colors.surface,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (dateText.isNotEmpty) ...[
                    Icon(
                      Icons.calendar_month_outlined,
                      size: 20,
                      color: colors.secondaryText,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      dateText,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.secondaryText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const Spacer(),
                  TicketStatusBadge(status: ticket.status),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ticket.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge?.copyWith(
                            color: colors.primaryText,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                        if (ticket.description.trim().isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            ticket.description.trim(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.secondaryText,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  TicketKindIcon(kind: detectTicketKind(ticket)),
                ],
              ),
              const SizedBox(height: 14),
              Divider(height: 1, color: colors.divider),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    if (showDecision)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TicketButton(
                            label: l10n.ticketApprove,
                            icon: Icons.check_rounded,
                            filled: true,
                            loading: busy,
                            onPressed: busy ? null : onApprove,
                          ),
                          const SizedBox(width: 8),
                          TicketButton(
                            label: l10n.ticketReject,
                            icon: Icons.close_rounded,
                            tone: TicketButtonTone.danger,
                            onPressed: busy ? null : onReject,
                          ),
                        ],
                      )
                    else
                      TicketButton(
                        label: l10n.ticketViewDetails,
                        icon: Icons.visibility_outlined,
                        tone: TicketButtonTone.soft,
                        onPressed: onOpen,
                      ),
                    _AssigneesSummary(assignees: ticket.assignees),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "تم إسناد الطلب إلى:" وصور المسؤولين متراكبة (حتى 3 ثم +N)، أو "لم يُسند
/// بعد" إن لم يُسند.
class _AssigneesSummary extends StatelessWidget {
  const _AssigneesSummary({required this.assignees});

  final List<TicketAssignee> assignees;

  static const int _maxShown = 3;
  static const double _avatar = 28;
  static const double _ring = 7;
  static const double _overlap = 22;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    if (assignees.isEmpty) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.person_off_outlined,
            size: 18,
            color: colors.secondaryText,
          ),
          const SizedBox(width: 6),
          Text(
            l10n.ticketNotAssigned,
            style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
          ),
        ],
      );
    }

    final shown = assignees.take(_maxShown).toList();
    final extra = assignees.length - shown.length;
    final slots = shown.length + (extra > 0 ? 1 : 0);
    final stackWidth = (_avatar + _ring) + (slots - 1) * _overlap;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.ticketAssignedTo,
          style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: stackWidth,
          height: _avatar + _ring,
          child: Stack(
            children: [
              for (var i = 0; i < shown.length; i++)
                PositionedDirectional(
                  start: i * _overlap,
                  child: MemberAvatar(
                    name: shown[i].person.name,
                    url: shown[i].person.avatarUrl,
                    size: _avatar,
                  ),
                ),
              if (extra > 0)
                PositionedDirectional(
                  start: shown.length * _overlap,
                  child: Container(
                    width: _avatar + _ring,
                    height: _avatar + _ring,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.surfaceElevated,
                      border: Border.all(color: colors.surface, width: 2),
                    ),
                    child: Text(
                      '+$extra',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.primaryText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
