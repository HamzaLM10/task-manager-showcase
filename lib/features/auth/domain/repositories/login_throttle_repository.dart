import '../entities/login_throttle.dart';

/// حالة قفل محاولات الدخول المحلية. منفصلة عن AuthRepository لأنها سياسة
/// جهاز لا علاقة لها بالسيرفر، لكن LoginUseCase ينسّق بينهما.
abstract interface class LoginThrottleRepository {
  /// الحالة الحالية للمعرّف (مع تجاهل سجل أقدم من 24 ساعة).
  Future<LoginThrottle> read(String identifier);

  /// يسجل محاولة فاشلة ويعيد الحالة الجديدة (قد تكون مقفلة).
  Future<LoginThrottle> registerFailure(String identifier);

  /// يفرض قفلاً بمدة محددة (عند استجابة 429 من السيرفر).
  Future<LoginThrottle> lockFor(String identifier, Duration duration);

  /// يمسح كل السجل بعد نجاح الدخول أو إعادة تعيين كلمة المرور.
  Future<void> reset(String identifier);
}
