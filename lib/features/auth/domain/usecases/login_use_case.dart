import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../entities/auth_session.dart';
import '../entities/login_throttle.dart';
import '../repositories/auth_repository.dart';
import '../repositories/login_throttle_repository.dart';

/// تسجيل دخول المدير مع فرض قفل المحاولات محلياً قبل الذهاب للسيرفر:
/// - إن كان المعرّف مقفلاً نرفض فوراً بلا طلب شبكة.
/// - كلمة المرور الخاطئة (401/422) تُسجل محاولة فاشلة.
/// - 429 من السيرفر يفرض قفلاً بمدة السيرفر.
/// - النجاح يصفّر السجل كله.
class LoginUseCase {
  const LoginUseCase(this._repository, this._throttle);

  final AuthRepository _repository;
  final LoginThrottleRepository _throttle;

  Future<Result<AuthSession>> call({
    required String identifier,
    required String password,
  }) async {
    final key = LoginThrottle.normalizeIdentifier(identifier);
    final status = await _throttle.read(key);
    final now = DateTime.now();
    if (status.isLockedAt(now)) {
      return Err(RateLimitedFailure(status.lockedUntil!));
    }

    final value = identifier.trim();
    final isEmail = value.contains('@');
    final result = await _repository.login(
      email: isEmail ? value : null,
      phone: isEmail ? null : value,
      password: password,
    );

    switch (result) {
      case Success<AuthSession>():
        await _throttle.reset(key);
        return result;
      case Err<AuthSession>(:final failure):
        if (failure is UnauthorizedFailure || failure is ValidationFailure) {
          final updated = await _throttle.registerFailure(key);
          final lockedUntil = updated.lockedUntil;
          if (lockedUntil != null && updated.isLockedAt(DateTime.now())) {
            return Err(RateLimitedFailure(lockedUntil));
          }
        } else if (failure is RateLimitedFailure) {
          final wait = failure.remainingAt(DateTime.now());
          if (wait > Duration.zero) {
            await _throttle.lockFor(key, wait);
          }
        }
        return result;
    }
  }
}
