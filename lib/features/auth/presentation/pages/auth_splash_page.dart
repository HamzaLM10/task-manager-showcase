import 'package:flutter/material.dart';
import 'package:task_manager/core/widgets/hamzaApp_mark.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/hamza_app_mark.dart';

/// تظهر أثناء استعادة الجلسة المخزنة عند فتح التطبيق.
class AuthSplashPage extends StatelessWidget {
  const AuthSplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const hamza_appLogo(height: 96),
            const SizedBox(height: 28),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
