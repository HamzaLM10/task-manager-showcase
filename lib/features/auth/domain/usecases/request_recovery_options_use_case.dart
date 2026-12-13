import '../../../../core/error/result.dart';
import '../entities/password_recovery.dart';
import '../repositories/password_recovery_repository.dart';

/// يحدد نوع المعرّف (بريد أو هاتف) بنفس قاعدة تسجيل الدخول ثم يطلب الخيارات.
class RequestRecoveryOptionsUseCase {
  const RequestRecoveryOptionsUseCase(this._repository);

  final PasswordRecoveryRepository _repository;

  Future<Result<RecoveryOptions>> call(String identifier) {
    final value = identifier.trim();
    final isEmail = value.contains('@');
    return _repository.requestOptions(
      email: isEmail ? value : null,
      phone: isEmail ? null : value,
    );
  }
}
