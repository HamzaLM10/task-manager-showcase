import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/request_recovery_options_use_case.dart';
import '../../domain/usecases/resend_recovery_code_use_case.dart';
import '../../domain/usecases/reset_password_use_case.dart';
import '../../domain/usecases/send_recovery_code_use_case.dart';
import 'forgot_password_event.dart';
import 'forgot_password_state.dart';

class ForgotPasswordBloc
    extends Bloc<ForgotPasswordEvent, ForgotPasswordState> {
  ForgotPasswordBloc({
    required RequestRecoveryOptionsUseCase requestOptions,
    required SendRecoveryCodeUseCase sendCode,
    required ResendRecoveryCodeUseCase resend,
    required ResetPasswordUseCase reset,
  }) : _requestOptions = requestOptions,
       _sendCode = sendCode,
       _resend = resend,
       _reset = reset,
       super(const ForgotPasswordInitial()) {
    on<ForgotPasswordIdentifierSubmitted>(_onIdentifierSubmitted);
    on<ForgotPasswordOptionSelected>(_onOptionSelected);
    on<ForgotPasswordCodeRequested>(_onCodeRequested);
    on<ForgotPasswordResendRequested>(_onResend);
    on<ForgotPasswordResetSubmitted>(_onReset);
    on<ForgotPasswordEditRequested>(_onEdit);
  }

  final RequestRecoveryOptionsUseCase _requestOptions;
  final SendRecoveryCodeUseCase _sendCode;
  final ResendRecoveryCodeUseCase _resend;
  final ResetPasswordUseCase _reset;

  Future<void> _onIdentifierSubmitted(
    ForgotPasswordIdentifierSubmitted event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    // منع الإرسال المزدوج (نفس أسلوب AuthBloc بلا bloc_concurrency).
    if (state is ForgotPasswordLoading) {
      return;
    }
    final identifier = event.identifier.trim();
    emit(ForgotPasswordLoading(identifier));
    final result = await _requestOptions(identifier);
    result.fold(
      (failure) =>
          emit(ForgotPasswordInitial(identifier: identifier, failure: failure)),
      (options) => emit(
        ForgotPasswordOptionsReady(
          identifier: identifier,
          recoveryToken: options.token,
          options: options.options,
          selectedOptionId: options.options.isEmpty
              ? null
              : options.options.first.id,
        ),
      ),
    );
  }

  void _onOptionSelected(
    ForgotPasswordOptionSelected event,
    Emitter<ForgotPasswordState> emit,
  ) {
    final current = state;
    if (current is! ForgotPasswordOptionsReady || current.sending) {
      return;
    }
    emit(
      current.copyWith(selectedOptionId: event.optionId, clearFailure: true),
    );
  }

  Future<void> _onCodeRequested(
    ForgotPasswordCodeRequested event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    final current = state;
    if (current is! ForgotPasswordOptionsReady || current.sending) {
      return;
    }
    final option = current.selectedOption;
    if (option == null) {
      return;
    }
    emit(current.copyWith(sending: true, clearFailure: true));
    final result = await _sendCode(
      recoveryToken: current.recoveryToken,
      optionId: option.id,
    );
    result.fold(
      (failure) => emit(current.copyWith(sending: false, failure: failure)),
      (reference) => emit(
        ForgotPasswordCodeSent(
          identifier: current.identifier,
          resetReference: reference,
          option: option,
        ),
      ),
    );
  }

  Future<void> _onResend(
    ForgotPasswordResendRequested event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    final current = state;
    if (current is! ForgotPasswordCodeSent || current.resending) {
      return;
    }
    emit(current.copyWith(resending: true, clearFailure: true));
    final result = await _resend(current.resetReference);
    result.fold(
      (failure) => emit(current.copyWith(resending: false, failure: failure)),
      (reference) => emit(
        current.copyWith(
          resetReference: reference,
          resending: false,
          clearFailure: true,
          resentCount: current.resentCount + 1,
        ),
      ),
    );
  }

  Future<void> _onReset(
    ForgotPasswordResetSubmitted event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    final current = state;
    if (current is! ForgotPasswordCodeSent || current.resending) {
      return;
    }
    emit(
      ForgotPasswordSubmitting(
        identifier: current.identifier,
        resetReference: current.resetReference,
        option: current.option,
      ),
    );
    final result = await _reset(
      identifier: current.identifier,
      resetReference: current.resetReference,
      code: event.code.trim(),
      password: event.password,
    );
    result.fold(
      (failure) => emit(current.copyWith(failure: failure)),
      (_) => emit(ForgotPasswordCompleted(current.identifier)),
    );
  }

  void _onEdit(
    ForgotPasswordEditRequested event,
    Emitter<ForgotPasswordState> emit,
  ) {
    final current = state;
    if (current is ForgotPasswordOptionsReady) {
      // لا نغادر الخطوة وطلب إرسال الرمز ما زال جارياً.
      if (current.sending) {
        return;
      }
      emit(ForgotPasswordInitial(identifier: current.identifier));
    } else if (current is ForgotPasswordCodeSent) {
      if (current.resending) {
        return;
      }
      emit(ForgotPasswordInitial(identifier: current.identifier));
    }
  }
}
