import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/resend_registration_code_use_case.dart';
import '../../domain/usecases/start_registration_use_case.dart';
import '../../domain/usecases/verify_registration_use_case.dart';
import 'registration_event.dart';
import 'registration_state.dart';

class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
  RegistrationBloc({
    required StartRegistrationUseCase start,
    required VerifyRegistrationUseCase verify,
    required ResendRegistrationCodeUseCase resend,
  }) : _start = start,
       _verify = verify,
       _resend = resend,
       super(const RegistrationInitial()) {
    on<RegistrationSubmitted>(_onSubmitted);
    on<RegistrationCodeSubmitted>(_onCodeSubmitted);
    on<RegistrationResendRequested>(_onResend);
    on<RegistrationEditRequested>(_onEdit);
  }

  final StartRegistrationUseCase _start;
  final VerifyRegistrationUseCase _verify;
  final ResendRegistrationCodeUseCase _resend;

  Future<void> _onSubmitted(
    RegistrationSubmitted event,
    Emitter<RegistrationState> emit,
  ) async {
    // منع الإرسال المزدوج (نفس أسلوب AuthBloc بلا bloc_concurrency).
    if (state is RegistrationSubmitting) {
      return;
    }
    emit(const RegistrationSubmitting());
    final result = await _start(event.draft);
    result.fold(
      (failure) => emit(RegistrationInitial(failure: failure)),
      (reference) => emit(
        RegistrationCodeRequired(draft: event.draft, reference: reference),
      ),
    );
  }

  Future<void> _onCodeSubmitted(
    RegistrationCodeSubmitted event,
    Emitter<RegistrationState> emit,
  ) async {
    final current = state;
    if (current is! RegistrationCodeRequired || current.resending) {
      return;
    }
    emit(
      RegistrationVerifying(draft: current.draft, reference: current.reference),
    );
    final result = await _verify(
      draft: current.draft,
      reference: current.reference,
      code: event.code.trim(),
    );
    result.fold(
      (failure) => emit(current.copyWith(failure: failure, resending: false)),
      (_) => emit(
        RegistrationCompleted(
          identifier: current.draft.loginIdentifier,
          password: current.draft.password,
        ),
      ),
    );
  }

  Future<void> _onResend(
    RegistrationResendRequested event,
    Emitter<RegistrationState> emit,
  ) async {
    final current = state;
    if (current is! RegistrationCodeRequired || current.resending) {
      return;
    }
    emit(current.copyWith(resending: true, clearFailure: true));
    final result = await _resend(current.reference);
    result.fold(
      (failure) => emit(current.copyWith(failure: failure, resending: false)),
      (_) => emit(
        current.copyWith(
          resending: false,
          clearFailure: true,
          resentCount: current.resentCount + 1,
        ),
      ),
    );
  }

  void _onEdit(
    RegistrationEditRequested event,
    Emitter<RegistrationState> emit,
  ) {
    if (state is RegistrationCodeRequired) {
      emit(const RegistrationInitial());
    }
  }
}
