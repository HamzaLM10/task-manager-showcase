import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/biometric_auth_service.dart';
import '../../../../core/auth/biometric_login_store.dart';
import '../../../../core/auth/session_expired_notifier.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/usecases/login_use_case.dart';
import '../../domain/usecases/logout_use_case.dart';
import '../../domain/usecases/refresh_tenant_use_case.dart';
import '../../domain/usecases/restore_session_use_case.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required LoginUseCase login,
    required LogoutUseCase logout,
    required RestoreSessionUseCase restoreSession,
    required RefreshTenantUseCase refreshTenant,
    required SessionExpiredNotifier sessionExpiredNotifier,
    required BiometricLoginStore biometricLogin,
    required BiometricAuthService biometrics,
  }) : _login = login,
       _logout = logout,
       _restoreSession = restoreSession,
       _refreshTenant = refreshTenant,
       _biometricLogin = biometricLogin,
       _biometrics = biometrics,
       super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginSubmitted>(_onLoginSubmitted);
    on<AuthBiometricLoginRequested>(_onBiometricLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthSessionExpired>(_onSessionExpired);
    on<AuthTenantRefreshRequested>(_onTenantRefreshRequested);

    _expiredSubscription = sessionExpiredNotifier.stream.listen(
      (_) => add(const AuthSessionExpired()),
    );
  }

  static const Duration _tenantRefreshInterval = Duration(minutes: 2);

  final LoginUseCase _login;
  final LogoutUseCase _logout;
  final RestoreSessionUseCase _restoreSession;
  final RefreshTenantUseCase _refreshTenant;
  final BiometricLoginStore _biometricLogin;
  final BiometricAuthService _biometrics;
  late final StreamSubscription<void> _expiredSubscription;

  /// آخر مرة نجح فيها الحصول على tenant من السيرفر (دخول أو تجديد).
  DateTime? _lastTenantRefresh;
  bool _isRefreshingTenant = false;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthChecking());
    if (!await _restoreSession.hasStoredSession()) {
      emit(const AuthUnauthenticated());
      return;
    }
    // إن كانت البصمة مفعّلة والجهاز يدعمها لا نفتح الجلسة تلقائياً؛ نعرض
    // شاشة الدخول مقفلة حتى ينجح التحقق الحيوي (أو يدخل بكلمة المرور).
    if (await _biometricLogin.isEnabled() && await _biometrics.isAvailable()) {
      emit(
        AuthBiometricLocked(
          identifier: await _biometricLogin.lastIdentifier() ?? '',
        ),
      );
      return;
    }
    final result = await _restoreSession();
    emit(
      result.fold<AuthState>((failure) {
        unawaited(_disableBiometricIfHardFailure(failure));
        return const AuthUnauthenticated();
      }, AuthAuthenticated.new),
    );
  }

  Future<void> _onLoginSubmitted(
    AuthLoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    // منع الإرسال المزدوج.
    if (state is AuthSubmitting) {
      return;
    }
    // أثناء القفل تبقى الشاشة في حالة القفل حتى لو أخطأ المستخدم كلمة المرور،
    // فلا يُمسح الكاش المحلي ولا يختفي زر البصمة.
    final lockedIdentifier = switch (state) {
      AuthBiometricLocked(:final identifier) => identifier,
      _ => null,
    };
    emit(const AuthSubmitting());
    final result = await _login(
      identifier: event.identifier,
      password: event.password,
    );
    emit(
      result.fold<AuthState>(
        (failure) => lockedIdentifier == null
            ? AuthUnauthenticated(failure: failure)
            : AuthBiometricLocked(
                identifier: lockedIdentifier,
                failure: failure,
              ),
        (session) {
          _lastTenantRefresh = DateTime.now();
          // لا يوجد مفتاح تشغيل في شاشة الدخول؛ نجاح الدخول يجهز البصمة
          // تلقائياً (ما لم يعطّلها المستخدم صراحةً من المزيد)، ويصبح رابط
          // البصمة فعالاً في الدخول التالي.
          unawaited(_enableBiometric(event.identifier));
          return AuthAuthenticated(session);
        },
      ),
    );
  }

  Future<void> _onBiometricLoginRequested(
    AuthBiometricLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthSubmitting || state is AuthBiometricChecking) {
      return;
    }
    final identifier = switch (state) {
      AuthBiometricLocked(:final identifier) => identifier,
      _ => '',
    };
    emit(AuthBiometricChecking(identifier: identifier));
    final result = await _restoreSession();
    switch (result) {
      case Success<AuthSession>(:final data):
        _lastTenantRefresh = DateTime.now();
        emit(AuthAuthenticated(data));
      case Err<AuthSession>(:final failure):
        if (failure is UnauthorizedFailure || failure is ForbiddenFailure) {
          // الجلسة المخزنة لم تعد صالحة، فلا معنى لإبقاء البصمة مفعّلة.
          await _safeDisableBiometric();
          emit(AuthUnauthenticated(failure: failure));
        } else {
          // عطل شبكة مثلاً: الجلسة قد تبقى صالحة، نعود لحالة القفل.
          emit(AuthBiometricLocked(identifier: identifier, failure: failure));
        }
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    // الـ repository يمسح الـ tokens محلياً دائماً، فنتجاهل نتيجة السيرفر.
    await _logout();
    await _safeDisableBiometric();
    emit(const AuthUnauthenticated());
  }

  void _onSessionExpired(AuthSessionExpired event, Emitter<AuthState> emit) {
    if (state is AuthAuthenticated) {
      unawaited(_safeDisableBiometric());
      emit(const AuthUnauthenticated(sessionExpired: true));
    }
  }

  /// الجلسة الباطلة أو حساب غير مصرّح له يعني أن الـ tokens لم تعد تصلح،
  /// فلا تُترك البصمة مفعّلة لجلسة ميتة.
  Future<void> _disableBiometricIfHardFailure(Failure failure) async {
    if (failure is UnauthorizedFailure || failure is ForbiddenFailure) {
      await _safeDisableBiometric();
    }
  }

  /// فشل التخزين الآمن لا يجب أن يمنع تغيير حالة المصادقة أو ترك التطبيق
  /// عالقاً؛ التفضيل بلا أثر عملياً إن ضاع.
  Future<void> _safeDisableBiometric() async {
    try {
      await _biometricLogin.disable();
    } catch (_) {
      // لا شيء نفعله هنا: الجلسة تُمسح على أي حال.
    }
  }

  Future<void> _enableBiometric(String identifier) async {
    try {
      // لا نعيد التفعيل بصمت إن كان المستخدم قد عطّلها بنفسه من المزيد.
      if (await _biometrics.isAvailable() &&
          !await _biometricLogin.isOptedOut()) {
        await _biometricLogin.enable(identifier);
      }
    } catch (_) {
      // فشل تجهيز البصمة لا يؤثر على الدخول بكلمة المرور.
    }
  }

  Future<void> _onTenantRefreshRequested(
    AuthTenantRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is! AuthAuthenticated || _isRefreshingTenant) {
      return;
    }
    final last = _lastTenantRefresh;
    if (last != null &&
        DateTime.now().difference(last) < _tenantRefreshInterval) {
      return;
    }

    _isRefreshingTenant = true;
    final result = await _refreshTenant();
    _isRefreshingTenant = false;

    // الحالة قد تغيرت أثناء الانتظار (خروج أو انتهاء جلسة).
    final latest = state;
    if (latest is! AuthAuthenticated) {
      return;
    }
    result.fold<void>(
      (failure) {
        // فشل التجديد لا يؤثر على الجلسة، نبقي tenant الحالي.
      },
      (tenant) {
        _lastTenantRefresh = DateTime.now();
        emit(
          AuthAuthenticated(
            AuthSession(
              user: latest.session.user,
              tenant: tenant,
              tokens: latest.session.tokens,
            ),
          ),
        );
      },
    );
  }

  @override
  Future<void> close() async {
    await _expiredSubscription.cancel();
    return super.close();
  }
}
