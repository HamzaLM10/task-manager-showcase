import '../../../../core/error/result.dart';
import '../repositories/password_recovery_repository.dart';

class ResendRecoveryCodeUseCase {
  const ResendRecoveryCodeUseCase(this._repository);

  final PasswordRecoveryRepository _repository;

  Future<Result<String>> call(String resetReference) {
    return _repository.resend(resetReference);
  }
}
