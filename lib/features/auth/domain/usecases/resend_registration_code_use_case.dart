import '../../../../core/error/result.dart';
import '../repositories/registration_repository.dart';

class ResendRegistrationCodeUseCase {
  const ResendRegistrationCodeUseCase(this._repository);

  final RegistrationRepository _repository;

  Future<Result<void>> call(String reference) {
    return _repository.resend(reference);
  }
}
