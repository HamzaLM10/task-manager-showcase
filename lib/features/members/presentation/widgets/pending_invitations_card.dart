import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/invitation.dart';
import 'invitation_row.dart';

/// ملخص الدعوات المعلّقة أسفل تبويب الأعضاء، مع "عرض الكل".
class PendingInvitationsCard extends StatelessWidget {
  const PendingInvitationsCard({
    super.key,
    required this.invitations,
    required this.onViewAll,
    this.onRevoke,
  });

  static const int _maxRows = 3;

  final List<Invitation> invitations;
  final VoidCallback onViewAll;
  final ValueChanged<Invitation>? onRevoke;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final shown = invitations.take(_maxRows).toList();
    final revoke = onRevoke;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card + 2),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.group_add_rounded, color: colors.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.tabInvitations,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primaryText,
                  ),
                ),
              ),
              Material(
                color: colors.surfaceElevated.withValues(alpha: 0.5),
                shape: const StadiumBorder(),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: onViewAll,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.viewAll,
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.primaryText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 11,
                          color: colors.primaryText,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < shown.length; i++) ...[
            Divider(height: 1, color: colors.divider),
            InvitationRow(
              invitation: shown[i],
              onRevoke: revoke == null ? null : () => revoke(shown[i]),
            ),
          ],
        ],
      ),
    );
  }
}
