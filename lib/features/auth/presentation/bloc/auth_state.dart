part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// قبل أي فحص (شاشة Splash).
final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// جارٍ استعادة الجلسة المخزنة.
final class AuthChecking extends AuthState {
  const AuthChecking();
}

/// جارٍ إرسال طلب تسجيل الدخول.
final class AuthSubmitting extends AuthState {
  const AuthSubmitting();
}

/// الجلسة المحفوظة موجودة والبصمة مفعّلة، لكن التطبيق مقفل حتى ينجح
/// التحقق الحيوي. [failure] يحمل خطأ محاولة دخول بكلمة المرور أثناء القفل
/// (لا خطأ البصمة نفسها) حتى يظهر للمستخدم دون إخراجه من حالة القفل.
final class AuthBiometricLocked extends AuthState {
  const AuthBiometricLocked({required this.identifier, this.failure});

  final String identifier;
  final Failure? failure;

  @override
  List<Object?> get props => [identifier, failure];
}

/// جارٍ فتح الجلسة بعد نجاح البصمة (قد يتطلب /auth/me).
final class AuthBiometricChecking extends AuthState {
  const AuthBiometricChecking({required this.identifier});

  final String identifier;

  @override
  List<Object?> get props => [identifier];
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.session);

  final AuthSession session;

  @override
  List<Object?> get props => [session];
}

/// غير مسجّل. [failure] يوجد فقط بعد محاولة دخول فاشلة،
/// و [sessionExpired] true عند انتهاء الجلسة أثناء الاستعمال.
final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({this.failure, this.sessionExpired = false});

  final Failure? failure;
  final bool sessionExpired;

  @override
  List<Object?> get props => [failure, sessionExpired];
}
