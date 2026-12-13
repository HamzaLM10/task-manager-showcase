// ignore_for_file: prefer_initializing_formals
import '../../../../core/error/result.dart';
import '../../domain/entities/registration_draft.dart';
import '../../domain/repositories/registration_repository.dart';
import '../datasources/registration_remote_data_source.dart';

class RegistrationRepositoryImpl implements RegistrationRepository {
  RegistrationRepositoryImpl({required RegistrationRemoteDataSource remote})
    : _remote = remote;

  final RegistrationRemoteDataSource _remote;

  @override
  Future<Result<String>> start(RegistrationDraft draft) {
    return guardResult(() => _remote.register(draft));
  }

  @override
  Future<Result<void>> verify({
    required RegistrationChannel channel,
    required String reference,
    required String code,
  }) {
    return guardResult<void>(() async {
      switch (channel) {
        case RegistrationChannel.email:
          await _remote.verifyEmail(reference: reference, code: code);
        case RegistrationChannel.whatsapp:
          await _remote.verifyWhatsapp(reference: reference, otp: code);
      }
    });
  }

  @override
  Future<Result<void>> resend(String reference) {
    return guardResult<void>(() => _remote.resend(reference));
  }

  @override
  Future<Result<void>> notifyAdmin(RegistrationDraft draft) {
    final email = draft.email;
    // الـ API يشترط work_email في هذا الطلب، فلا يُرسل لمن سجّل بالهاتف فقط.
    if (email == null || email.trim().isEmpty) {
      return Future.value(const Success<void>(null));
    }
    return guardResult<void>(() => _remote.submitAdminRequest(draft));
  }
}
