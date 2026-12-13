import '../../../../core/error/result.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class RestoreSessionUseCase {
  const RestoreSessionUseCase(this._repository);

  final AuthRepository _repository;

  Future<bool> hasStoredSession() => _repository.hasStoredSession();

  Future<Result<AuthSession>> call() => _repository.restoreSession();
}
