// ignore_for_file: prefer_initializing_formals
import '../../../../core/error/result.dart';
import '../../domain/entities/password_recovery.dart';
import '../../domain/repositories/password_recovery_repository.dart';
import '../datasources/password_recovery_remote_data_source.dart';
import '../mappers/password_recovery_mappers.dart';

class PasswordRecoveryRepositoryImpl implements PasswordRecoveryRepository {
  PasswordRecoveryRepositoryImpl({
    required PasswordRecoveryRemoteDataSource remote,
  }) : _remote = remote;

  final PasswordRecoveryRemoteDataSource _remote;

  @override
  Future<Result<RecoveryOptions>> requestOptions({
    String? email,
    String? phone,
  }) {
    return guardResult(() async {
      final model = await _remote.requestOptions(email: email, phone: phone);
      return model.toEntity();
    });
  }

  @override
  Future<Result<String>> sendCode({
    required String recoveryToken,
    required String optionId,
  }) {
    return guardResult(
      () => _remote.sendCode(recoveryToken: recoveryToken, optionId: optionId),
    );
  }

  @override
  Future<Result<String>> resend(String resetReference) {
    return guardResult(() => _remote.resend(resetReference));
  }

  @override
  Future<Result<void>> reset({
    required String resetReference,
    required String code,
    required String password,
  }) {
    return guardResult<void>(
      () => _remote.reset(
        resetReference: resetReference,
        code: code,
        password: password,
      ),
    );
  }
}
