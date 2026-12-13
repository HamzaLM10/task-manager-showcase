import 'package:flutter/material.dart';

import '../error/failure_l10n.dart';
import '../error/failures.dart';
import '../theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

void showFailure(BuildContext context, Failure failure) {
  final base = failure.localized(AppLocalizations.of(context)!);
  // أخطاء التحقق: نُلحق اسم الحقل ورسالة السيرفر ليعرف المستخدم ما المرفوض.
  if (failure is ValidationFailure && failure.fieldErrors.isNotEmpty) {
    final details = failure.fieldErrors.entries
        .take(3)
        .map((e) => '${e.key}: ${e.value.join(' ')}')
        .join('\n');
    showMessage(context, '$base\n$details');
    return;
  }
  showMessage(context, base);
}

/// حوار تأكيد. [destructive] يلوّن زر التأكيد بلون الخطر.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: destructive
                ? TextButton.styleFrom(
                    foregroundColor: dialogContext.colors.danger,
                  )
                : null,
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
