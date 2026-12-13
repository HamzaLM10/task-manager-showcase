import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/password_recovery.dart';

sealed class ForgotPasswordState extends Equatable {
  const ForgotPasswordState();

  @override
  List<Object?> get props => [];
}

/// خطوة إدخال البريد أو الهاتف. failure يحمل آخر خطأ من الإرسال (إن وُجد).
final class ForgotPasswordInitial extends ForgotPasswordState {
  const ForgotPasswordInitial({this.identifier = '', this.failure});

  final String identifier;
  final Failure? failure;

  @override
  List<Object?> get props => [identifier, failure];
}

/// جارٍ طلب جهات الاستلام من السيرفر.
final class ForgotPasswordLoading extends ForgotPasswordState {
  const ForgotPasswordLoading(this.identifier);

  final String identifier;

  @override
  List<Object?> get props => [identifier];
}

/// خطوة اختيار جهة الاستلام. sending true أثناء إرسال الرمز.
final class ForgotPasswordOptionsReady extends ForgotPasswordState {
  const ForgotPasswordOptionsReady({
    required this.identifier,
    required this.recoveryToken,
    required this.options,
    required this.selectedOptionId,
    this.failure,
    this.sending = false,
  });

  final String identifier;
  final String recoveryToken;
  final List<RecoveryOption> options;
  final String? selectedOptionId;
  final Failure? failure;
  final bool sending;

  RecoveryOption? get selectedOption {
    for (final option in options) {
      if (option.id == selectedOptionId) {
        return option;
      }
    }
    return null;
  }

  ForgotPasswordOptionsReady copyWith({
    String? selectedOptionId,
    Failure? failure,
    bool clearFailure = false,
    bool? sending,
  }) {
    return ForgotPasswordOptionsReady(
      identifier: identifier,
      recoveryToken: recoveryToken,
      options: options,
      selectedOptionId: selectedOptionId ?? this.selectedOptionId,
      failure: clearFailure ? null : (failure ?? this.failure),
      sending: sending ?? this.sending,
    );
  }

  @override
  List<Object?> get props => [
    identifier,
    recoveryToken,
    options,
    selectedOptionId,
    failure,
    sending,
  ];
}

/// خطوة الرمز وكلمة المرور الجديدة. resentCount يزيد مع كل إعادة إرسال
/// ناجحة حتى تعيد الشاشة تشغيل عدّاد الانتظار.
final class ForgotPasswordCodeSent extends ForgotPasswordState {
  const ForgotPasswordCodeSent({
    required this.identifier,
    required this.resetReference,
    required this.option,
    this.failure,
    this.resending = false,
    this.resentCount = 0,
  });

  final String identifier;
  final String resetReference;
  final RecoveryOption option;
  final Failure? failure;
  final bool resending;
  final int resentCount;

  ForgotPasswordCodeSent copyWith({
    String? resetReference,
    Failure? failure,
    bool clearFailure = false,
    bool? resending,
    int? resentCount,
  }) {
    return ForgotPasswordCodeSent(
      identifier: identifier,
      resetReference: resetReference ?? this.resetReference,
      option: option,
      failure: clearFailure ? null : (failure ?? this.failure),
      resending: resending ?? this.resending,
      resentCount: resentCount ?? this.resentCount,
    );
  }

  @override
  List<Object?> get props => [
    identifier,
    resetReference,
    option,
    failure,
    resending,
    resentCount,
  ];
}

/// جارٍ التحقق من الرمز وحفظ كلمة المرور. نحتفظ بجهة الاستلام لعرض نفس
/// الخطوة أثناء الانتظار بدل وميض شاشة فارغة.
final class ForgotPasswordSubmitting extends ForgotPasswordState {
  const ForgotPasswordSubmitting({
    required this.identifier,
    required this.resetReference,
    required this.option,
  });

  final String identifier;
  final String resetReference;
  final RecoveryOption option;

  @override
  List<Object?> get props => [identifier, resetReference, option];
}

/// تمت إعادة التعيين. الشاشة تعرض نجاحاً ثم تعيد المعرّف لصفحة الدخول.
final class ForgotPasswordCompleted extends ForgotPasswordState {
  const ForgotPasswordCompleted(this.identifier);

  final String identifier;

  @override
  List<Object?> get props => [identifier];
}
