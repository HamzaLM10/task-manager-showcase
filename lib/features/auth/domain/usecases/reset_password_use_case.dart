import '../../../../core/error/result.dart';
import '../entities/login_throttle.dart';
import '../repositories/login_throttle_repository.dart';
import '../repositories/password_recovery_repository.dart';

/// بعد نجاح إعادة التعيين نمسح قفل المحاولات لهذا المعرّف: المستخدم أثبت
/// ملكيته للحساب عبر الرمز، فلا معنى لإبقائه محظوراً.
class ResetPasswordUseCase {
  const ResetPasswordUseCase(this._repository, this._throttle);

  final PasswordRecoveryRepository _repository;
  final LoginThrottleRepository _throttle;

  Future<Result<void>> call({
    required String identifier,
    required String resetReference,
    required String code,
    required String password,
  }) async {
    final result = await _repository.reset(
      resetReference: resetReference,
      code: code,
      password: password,
    );
    if (result is Success<void>) {
      await _throttle.reset(LoginThrottle.normalizeIdentifier(identifier));
    }
    return result;
  }
}
