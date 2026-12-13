import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/invitation.dart';
import 'time_ago.dart';

extension InvitationStatusL10n on Invitation {
  String statusLabel(AppLocalizations l10n) {
    return switch (status) {
      InvitationStatus.pending => l10n.invitationPending,
      InvitationStatus.accepted => l10n.invitationAccepted,
      InvitationStatus.expired => l10n.invitationExpired,
      InvitationStatus.revoked => l10n.invitationRevoked,
      InvitationStatus.unknown => rawStatus,
    };
  }

  Color statusColor(AppColorTokens colors) {
    return switch (status) {
      InvitationStatus.pending => colors.warning,
      InvitationStatus.accepted => colors.success,
      InvitationStatus.expired => colors.placeholder,
      InvitationStatus.revoked => colors.danger,
      InvitationStatus.unknown => colors.placeholder,
    };
  }
}

/// صف دعوة: صورة رمزية بساعة، البريد، التاريخ والمدة، وزر إلغاء اختياري.
/// الدعوة لا تُقبل من المدير (القبول من المدعو نفسه)، لذلك لا يوجد زر ✓.
class InvitationRow extends StatelessWidget {
  const InvitationRow({
    super.key,
    required this.invitation,
    this.onRevoke,
    this.showStatus = false,
  });

  final Invitation invitation;
  final VoidCallback? onRevoke;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final created = invitation.createdAt?.toLocal();
    final statusColor = invitation.statusColor(colors);
    final positionName = invitation.position?.name;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colors.surfaceElevated.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  invitation.channel == InvitationChannel.whatsapp
                      ? Icons.chat_rounded
                      : Icons.mail_rounded,
                  color: colors.placeholder,
                  size: 24,
                ),
              ),
              PositionedDirectional(
                end: -2,
                bottom: -2,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.surface, width: 2),
                  ),
                  child: const Icon(
                    Icons.access_time_filled_rounded,
                    size: 10,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invitation.contact,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.primaryText,
                  ),
                ),
                if (positionName != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    positionName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelMedium?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
                ],
                if (invitation.assignedRoles.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    invitation.assignedRoles.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                if (invitation.deliveryFailed) ...[
                  const SizedBox(height: 2),
                  Text(
                    l10n.inviteDeliveryFailed,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                if (created != null) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 12,
                        color: colors.secondaryText,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${DateFormat.yMMMd(locale).format(created)}'
                          ' · ${timeAgo(l10n, created)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (showStatus) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                invitation.statusLabel(l10n),
                style: textTheme.labelSmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
          if (onRevoke != null) ...[
            const SizedBox(width: 8),
            Tooltip(
              message: l10n.revokeInvitation,
              child: Material(
                color: colors.surfaceElevated.withValues(alpha: 0.5),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onRevoke,
                  child: SizedBox(
                    width: 38,
                    height: 38,
                    child: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: colors.primaryText,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
