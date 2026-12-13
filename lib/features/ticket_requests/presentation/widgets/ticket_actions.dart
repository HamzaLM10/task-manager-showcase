import 'package:flutter/material.dart';

import '../../../../core/error/result.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/ticket_request.dart';
import 'ticket_sheets.dart';

typedef TicketReviewFn = Future<Result<TicketRequest>> Function(
  TicketRequest ticket, {
  required bool approve,
  String? rejectionReason,
});

typedef TicketAssignFn = Future<Result<TicketRequest>> Function(
  TicketRequest ticket, {
  required List<int> assigneeIds,
  String? note,
});

/// قرارات المدير على الطلب (موافقة، رفض، إسناد) بتدفقها الكامل: تأكيد أو
/// ورقة إدخال، ثم الاستدعاء، ثم رسالة النتيجة. تُستعمل من القائمة والتفاصيل
/// بنفس السلوك؛ كل منهما يمرّر دوال الـ cubit الخاص به.
class TicketActions {
  const TicketActions({required this.review, required this.assign});

  final TicketReviewFn review;
  final TicketAssignFn assign;

  Future<void> approve(BuildContext context, TicketRequest ticket) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await confirmDialog(
      context,
      title: l10n.ticketApproveTitle,
      body: l10n.ticketApproveBody(ticket.title),
      confirmLabel: l10n.ticketApprove,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    final result = await review(ticket, approve: true);
    if (!context.mounted) {
      return;
    }
    result.fold(
      (failure) => showFailure(context, failure),
      (updated) {
        // طلب بلا مسؤولين: نعرض اختصار "إسناد" في الرسالة نفسها.
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.ticketApprovedDone),
              action: updated.assignees.isEmpty
                  ? SnackBarAction(
                      label: l10n.ticketAssign,
                      onPressed: () {
                        if (context.mounted) {
                          assignTo(context, updated);
                        }
                      },
                    )
                  : null,
            ),
          );
      },
    );
  }

  Future<void> reject(BuildContext context, TicketRequest ticket) async {
    final l10n = AppLocalizations.of(context)!;
    final reason = await showRejectTicketSheet(context, ticket: ticket);
    if (reason == null || !context.mounted) {
      return;
    }
    final result = await review(
      ticket,
      approve: false,
      rejectionReason: reason,
    );
    if (!context.mounted) {
      return;
    }
    result.fold(
      (failure) => showFailure(context, failure),
      (_) => showMessage(context, l10n.ticketRejectedDone),
    );
  }

  Future<void> assignTo(BuildContext context, TicketRequest ticket) async {
    final l10n = AppLocalizations.of(context)!;
    final input = await showAssignTicketSheet(context, ticket: ticket);
    if (input == null || !context.mounted) {
      return;
    }
    final result = await assign(
      ticket,
      assigneeIds: input.ids,
      note: input.note,
    );
    if (!context.mounted) {
      return;
    }
    result.fold(
      (failure) => showFailure(context, failure),
      (_) => showMessage(context, l10n.ticketAssignedDone),
    );
  }
}
