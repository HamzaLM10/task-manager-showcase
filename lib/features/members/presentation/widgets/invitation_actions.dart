import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/invitation.dart';
import '../cubit/invitations_cubit.dart';
import '../../../../core/widgets/app_feedback.dart';

/// تأكيد ثم إلغاء الدعوة. يُستخدم من تبويب الدعوات ومن ملخص تبويب الأعضاء.
Future<void> confirmAndRevoke(
  BuildContext context,
  InvitationsCubit cubit,
  Invitation invitation,
) async {
  final l10n = AppLocalizations.of(context)!;
  final ok = await confirmDialog(
    context,
    title: l10n.revokeInvitationTitle,
    body: l10n.revokeInvitationBody(invitation.contact),
    confirmLabel: l10n.revokeInvitation,
    destructive: true,
  );
  if (!ok || !context.mounted) {
    return;
  }
  final failure = await cubit.revoke(invitation);
  if (!context.mounted) {
    return;
  }
  if (failure == null) {
    showMessage(context, l10n.invitationRevokedDone);
  } else {
    showFailure(context, failure);
  }
}
