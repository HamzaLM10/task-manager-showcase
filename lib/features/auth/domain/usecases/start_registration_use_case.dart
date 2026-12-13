import '../../../../core/error/result.dart';
import '../entities/registration_draft.dart';
import '../repositories/registration_repository.dart';

class StartRegistrationUseCase {
  const StartRegistrationUseCase(this._repository);

  final RegistrationRepository _repository;

  Future<Result<String>> call(RegistrationDraft draft) {
    return _repository.start(draft);
  }
}
