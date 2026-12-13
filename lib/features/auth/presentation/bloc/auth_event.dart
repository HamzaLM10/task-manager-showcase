part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// يُرسل عند فتح التطبيق: يحاول استعادة الجلسة المخزنة.
final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class AuthLoginSubmitted extends AuthEvent {
  const AuthLoginSubmitted({required this.identifier, required this.password});

  final String identifier;
  final String password;

  @override
  List<Object?> get props => [identifier, password];
}

/// المستخدم نجح في بصمة الجهاز، فنفتح الجلسة المخزنة (restoreSession).
/// فشل البصمة نفسه لا يصل إلى الـ Bloc: الشاشة تتولى حوار النظام.
final class AuthBiometricLoginRequested extends AuthEvent {
  const AuthBiometricLoginRequested();
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// يُرسل عندما يعلن session_expired_notifier أن التجديد فشل نهائياً.
final class AuthSessionExpired extends AuthEvent {
  const AuthSessionExpired();
}

/// يُرسل عند عودة التطبيق للواجهة: يعيد قراءة tenant (features و allows_writes).
final class AuthTenantRefreshRequested extends AuthEvent {
  const AuthTenantRefreshRequested();
}
