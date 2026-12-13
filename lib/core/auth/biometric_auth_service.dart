import 'package:local_auth/local_auth.dart';

/// نتيجة محاولة البصمة كما تعرضها الواجهة، بدل تسريب استثناءات المكتبة.
enum BiometricAuthResult { success, failed, cancelled, unavailable, lockedOut }

/// غلاف رقيق حول local_auth: كل ما يخص بصمة الجهاز (دعم، تسجيل، تحقق)
/// في مكان واحد، فلا تعرف بقية الطبقات شيئاً عن المكتبة أو منصاتها.
class BiometricAuthService {
  BiometricAuthService([LocalAuthentication? authentication])
    : _authentication = authentication ?? LocalAuthentication();

  final LocalAuthentication _authentication;

  /// true فقط إذا كان الجهاز يدعم البصمة ومسجّلة عليه بصمة واحدة على الأقل.
  /// لا نكتفي بـ isDeviceSupported لأنها قد تعني PIN/Pattern أيضاً.
  Future<bool> isAvailable() async {
    try {
      if (!await _authentication.isDeviceSupported()) {
        return false;
      }
      if (!await _authentication.canCheckBiometrics) {
        return false;
      }
      final enrolled = await _authentication.getAvailableBiometrics();
      return enrolled.isNotEmpty;
    } catch (_) {
      // منصة لا تدعم البصمة (مثل سطح المكتب أو المتصفح) أو خطأ في القناة.
      return false;
    }
  }

  /// يعرض حوار النظام. success فقط عند نجاح التحقق؛ إلغاء المستخدم ليس خطأ
  /// نعرضه كرسالة، ولذلك نفصله عن failed.
  Future<BiometricAuthResult> authenticate({required String reason}) async {
    try {
      final passed = await _authentication.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        // تسجيل الدخول ليس عملية دفع، فلا حاجة لتأكيد إضافي بعد التعرف.
        sensitiveTransaction: false,
        // إذا أطفأ المستخدم الشاشة أثناء الحوار ثم عاد نكمل المحاولة.
        persistAcrossBackgrounding: true,
      );
      return passed ? BiometricAuthResult.success : BiometricAuthResult.failed;
    } on LocalAuthException catch (error) {
      return switch (error.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.userRequestedFallback =>
          BiometricAuthResult.cancelled,
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable =>
          BiometricAuthResult.unavailable,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout =>
          BiometricAuthResult.lockedOut,
        _ => BiometricAuthResult.failed,
      };
    } catch (_) {
      return BiometricAuthResult.failed;
    }
  }
}
