import '../../../../core/error/result.dart';
import '../entities/registration_draft.dart';

abstract interface class RegistrationRepository {
  /// يرسل بيانات التسجيل ويعيد registration_reference الذي يُستعمل في التحقق.
  Future<Result<String>> start(RegistrationDraft draft);

  Future<Result<void>> verify({
    required RegistrationChannel channel,
    required String reference,
    required String code,
  });

  Future<Result<void>> resend(String reference);

  /// إشعار الـ super admin بتسجيل شركة جديدة (لا موافقة ولا رفض).
  Future<Result<void>> notifyAdmin(RegistrationDraft draft);
}
