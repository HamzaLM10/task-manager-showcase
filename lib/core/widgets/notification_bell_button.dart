import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import '../notifications/unread_badge_cubit.dart';
import '../theme/app_colors.dart';

/// زر الجرس الدائري الموحّد في ترويسات الصفحات، بشارة عدد غير المقروء
/// (من [UnreadBadgeCubit] المشترك).
class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final count = context.watch<UnreadBadgeCubit>().state;
    return Tooltip(
      message: AppLocalizations.of(context)!.notifications,
      child: Material(
        color: colors.surface,
        shape: CircleBorder(side: BorderSide(color: colors.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 46,
            height: 46,
            child: Center(
              child: Badge(
                isLabelVisible: count > 0,
                backgroundColor: colors.danger,
                textColor: Colors.white,
                label: Text(count > 99 ? '99+' : '$count'),
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 24,
                  color: colors.primaryText,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
