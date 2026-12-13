import 'dart:async';

import '../../../../core/error/result.dart';
import '../entities/registration_draft.dart';
import '../repositories/registration_repository.dart';

class VerifyRegistrationUseCase {
  const VerifyRegistrationUseCase(this._repository);

  final RegistrationRepository _repository;

  /// يتحقق من الكود، وعند النجاح يرسل إشعاراً للـ super admin بأفضل جهد
  /// (دون انتظاره، وفشله لا يؤثر على التسجيل).
  Future<Result<void>> call({
    required RegistrationDraft draft,
    required String reference,
    required String code,
  }) async {
    final result = await _repository.verify(
      channel: draft.channel,
      reference: reference,
      code: code,
    );
    if (result is Success<void>) {
      unawaited(_repository.notifyAdmin(draft));
    }
    return result;
  }
}
