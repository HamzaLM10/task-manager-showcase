import '../../../../core/error/result.dart';
import '../repositories/password_recovery_repository.dart';

class SendRecoveryCodeUseCase {
  const SendRecoveryCodeUseCase(this._repository);

  final PasswordRecoveryRepository _repository;

  Future<Result<String>> call({
    required String recoveryToken,
    required String optionId,
  }) {
    return _repository.sendCode(
      recoveryToken: recoveryToken,
      optionId: optionId,
    );
  }
}
