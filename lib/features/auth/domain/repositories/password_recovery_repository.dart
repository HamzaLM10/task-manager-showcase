import '../../../../core/error/result.dart';
import '../entities/password_recovery.dart';

abstract interface class PasswordRecoveryRepository {
  /// يجلب جهات الاتصال الموثّقة (بريد أو هاتف) مع recovery_token.
  Future<Result<RecoveryOptions>> requestOptions({
    String? email,
    String? phone,
  });

  /// يرسل الرمز إلى الجهة المختارة ويعيد reset_reference.
  Future<Result<String>> sendCode({
    required String recoveryToken,
    required String optionId,
  });

  /// يعيد إرسال الرمز ويعيد reset_reference (قد يتغير).
  Future<Result<String>> resend(String resetReference);

  /// يتحقق من الرمز ويضع كلمة المرور الجديدة.
  Future<Result<void>> reset({
    required String resetReference,
    required String code,
    required String password,
  });
}
