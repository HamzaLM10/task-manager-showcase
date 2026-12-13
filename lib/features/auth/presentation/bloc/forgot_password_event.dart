/// أحداث شاشة استعادة كلمة المرور. الشاشة ثلاث خطوات:
/// المعرّف → اختيار جهة الاستلام → الرمز وكلمة المرور الجديدة.
sealed class ForgotPasswordEvent {
  const ForgotPasswordEvent();
}

final class ForgotPasswordIdentifierSubmitted extends ForgotPasswordEvent {
  const ForgotPasswordIdentifierSubmitted(this.identifier);

  final String identifier;
}

final class ForgotPasswordOptionSelected extends ForgotPasswordEvent {
  const ForgotPasswordOptionSelected(this.optionId);

  final String optionId;
}

/// المستخدم ضغط "إرسال الرمز" بعد اختيار الجهة.
final class ForgotPasswordCodeRequested extends ForgotPasswordEvent {
  const ForgotPasswordCodeRequested();
}

final class ForgotPasswordResendRequested extends ForgotPasswordEvent {
  const ForgotPasswordResendRequested();
}

final class ForgotPasswordResetSubmitted extends ForgotPasswordEvent {
  const ForgotPasswordResetSubmitted({
    required this.code,
    required this.password,
  });

  final String code;
  final String password;
}

/// الرجوع من خطوة الاختيار أو الرمز إلى إدخال المعرّف من جديد.
final class ForgotPasswordEditRequested extends ForgotPasswordEvent {
  const ForgotPasswordEditRequested();
}
