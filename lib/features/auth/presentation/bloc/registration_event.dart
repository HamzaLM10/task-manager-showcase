import '../../domain/entities/registration_draft.dart';

sealed class RegistrationEvent {
  const RegistrationEvent();
}

/// المستخدم أرسل نموذج التسجيل.
final class RegistrationSubmitted extends RegistrationEvent {
  const RegistrationSubmitted(this.draft);

  final RegistrationDraft draft;
}

/// المستخدم أدخل كود التحقق.
final class RegistrationCodeSubmitted extends RegistrationEvent {
  const RegistrationCodeSubmitted(this.code);

  final String code;
}

final class RegistrationResendRequested extends RegistrationEvent {
  const RegistrationResendRequested();
}

/// الرجوع من خطوة الكود إلى النموذج لتعديل البيانات.
final class RegistrationEditRequested extends RegistrationEvent {
  const RegistrationEditRequested();
}
