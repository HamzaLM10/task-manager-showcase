import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import 'auth_splash_page.dart';
import 'login_page.dart';

/// يختار شاشة منطقة المصادقة حسب حالة الجلسة. صفحة Login تبقى نفسها أثناء
/// الإرسال والفشل والقفل بالبصمة، فلا تضيع النصوص المكتوبة في الحقول.
///
/// الانتقال بعد الدخول لم يعد هنا: الـ router (app/app_router.dart) يوجّه
/// المسجَّل إلى الصفحة الرئيسية. حالة AuthAuthenticated تظهر لإطار واحد فقط
/// قبل التوجيه، فنعرض فيها الـ Splash لتفادي وميض شاشة Login.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return switch (state) {
          AuthAuthenticated() ||
          AuthInitial() ||
          AuthChecking() => const AuthSplashPage(),
          AuthSubmitting() ||
          AuthUnauthenticated() ||
          AuthBiometricLocked() ||
          AuthBiometricChecking() => const LoginPage(),
        };
      },
    );
  }
}
