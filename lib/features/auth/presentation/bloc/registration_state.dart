import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/registration_draft.dart';

sealed class RegistrationState extends Equatable {
  const RegistrationState();

  @override
  List<Object?> get props => [];
}

/// خطوة النموذج. failure يحمل آخر خطأ من الإرسال (إن وُجد).
final class RegistrationInitial extends RegistrationState {
  const RegistrationInitial({this.failure});

  final Failure? failure;

  @override
  List<Object?> get props => [failure];
}

final class RegistrationSubmitting extends RegistrationState {
  const RegistrationSubmitting();
}

/// خطوة إدخال الكود. resentCount يزيد مع كل إعادة إرسال ناجحة
/// حتى تعيد الشاشة تشغيل عدّاد الانتظار.
final class RegistrationCodeRequired extends RegistrationState {
  const RegistrationCodeRequired({
    required this.draft,
    required this.reference,
    this.failure,
    this.resending = false,
    this.resentCount = 0,
  });

  final RegistrationDraft draft;
  final String reference;
  final Failure? failure;
  final bool resending;
  final int resentCount;

  RegistrationCodeRequired copyWith({
    Failure? failure,
    bool clearFailure = false,
    bool? resending,
    int? resentCount,
  }) {
    return RegistrationCodeRequired(
      draft: draft,
      reference: reference,
      failure: clearFailure ? null : (failure ?? this.failure),
      resending: resending ?? this.resending,
      resentCount: resentCount ?? this.resentCount,
    );
  }

  @override
  List<Object?> get props => [
    draft,
    reference,
    failure,
    resending,
    resentCount,
  ];
}

final class RegistrationVerifying extends RegistrationState {
  const RegistrationVerifying({required this.draft, required this.reference});

  final RegistrationDraft draft;
  final String reference;

  @override
  List<Object?> get props => [draft, reference];
}

/// تم التحقق وإنشاء الشركة. الشاشة تنفذ الدخول التلقائي بهذه البيانات.
final class RegistrationCompleted extends RegistrationState {
  const RegistrationCompleted({
    required this.identifier,
    required this.password,
  });

  final String identifier;
  final String password;

  @override
  List<Object?> get props => [identifier, password];
}
