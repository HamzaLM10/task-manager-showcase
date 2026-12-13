import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:task_manager/core/widgets/hamzaApp_mark.dart';

import '../../../../core/error/failure_l10n.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/hamza_app_mark.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/password_recovery.dart';
import '../bloc/forgot_password_bloc.dart';
import '../bloc/forgot_password_event.dart';
import '../bloc/forgot_password_state.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/lockout_countdown.dart';
import '../widgets/login_gradient_button.dart';

/// أقل مدة قبل السماح بإعادة إرسال الرمز (ثوانٍ).
const int _resendCooldownSeconds = 60;

final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
final RegExp _phonePattern = RegExp(r'^\+?[0-9]{7,20}$');

/// استعادة كلمة المرور على ثلاث خطوات: المعرّف → اختيار جهة الاستلام →
/// الرمز وكلمة المرور الجديدة. تعيد المعرّف عبر pop حتى تملأه صفحة الدخول.
class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ForgotPasswordBloc>(
      create: (_) => GetIt.I<ForgotPasswordBloc>(),
      child: const _ForgotPasswordView(),
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final GlobalKey<FormState> _identifierFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _resetFormKey = GlobalKey<FormState>();
  final TextEditingController _identifier = TextEditingController();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _obscure = true;

  Timer? _timer;
  int _secondsLeft = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _identifier.dispose();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendCooldownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        timer.cancel();
      }
    });
  }

  void _submitIdentifier() {
    final form = _identifierFormKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<ForgotPasswordBloc>().add(
      ForgotPasswordIdentifierSubmitted(_identifier.text.trim()),
    );
  }

  void _submitReset() {
    final form = _resetFormKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<ForgotPasswordBloc>().add(
      ForgotPasswordResetSubmitted(
        code: _code.text.trim(),
        password: _password.text,
      ),
    );
  }

  String _normalizedPhone() =>
      _identifier.text.replaceAll(RegExp(r'[\s\-]'), '');

  void _handleBack(ForgotPasswordState state) {
    switch (state) {
      case ForgotPasswordCompleted(:final identifier):
        Navigator.of(context).pop(identifier);
      case ForgotPasswordOptionsReady() || ForgotPasswordCodeSent():
        context.read<ForgotPasswordBloc>().add(
          const ForgotPasswordEditRequested(),
        );
      case ForgotPasswordSubmitting() || ForgotPasswordLoading():
        break;
      case ForgotPasswordInitial():
        Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return BlocConsumer<ForgotPasswordBloc, ForgotPasswordState>(
      listenWhen: (previous, current) =>
          current is ForgotPasswordCompleted ||
          (current is ForgotPasswordCodeSent &&
              (previous is! ForgotPasswordCodeSent ||
                  previous.resentCount != current.resentCount)) ||
          (current is ForgotPasswordInitial &&
              (previous is ForgotPasswordOptionsReady ||
                  previous is ForgotPasswordCodeSent)),
      listener: (context, state) {
        if (state is ForgotPasswordCodeSent) {
          final resent = state.resentCount > 0;
          _startCooldown();
          if (resent) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l10n.codeResent)));
          }
        } else if (state is ForgotPasswordInitial &&
            state.identifier.isNotEmpty &&
            _identifier.text != state.identifier) {
          _identifier.text = state.identifier;
        }
      },
      builder: (context, state) {
        final canLeave = state is ForgotPasswordInitial;
        return PopScope(
          canPop: canLeave,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) {
              return;
            }
            if (state is ForgotPasswordCompleted) {
              // الرجوع من شاشة النجاح يمرر المعرّف أيضاً لصفحة الدخول.
              Navigator.of(context).pop(state.identifier);
            } else if (state is ForgotPasswordOptionsReady ||
                state is ForgotPasswordCodeSent) {
              context.read<ForgotPasswordBloc>().add(
                const ForgotPasswordEditRequested(),
              );
            }
          },
          child: Scaffold(
            backgroundColor: colors.background,
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(onBack: () => _handleBack(state)),
                        const SizedBox(height: 24),
                        switch (state) {
                          ForgotPasswordInitial() || ForgotPasswordLoading() =>
                            _buildIdentifierStep(context, l10n, state),
                          ForgotPasswordOptionsReady() => _buildOptionsStep(
                            context,
                            l10n,
                            state,
                          ),
                          ForgotPasswordCodeSent() ||
                          ForgotPasswordSubmitting() => _buildResetStep(
                            context,
                            l10n,
                            state,
                          ),
                          ForgotPasswordCompleted() => _buildSuccessStep(
                            context,
                            l10n,
                            state,
                          ),
                        },
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ------------------------------------------------------------ المعرّف

  Widget _buildIdentifierStep(
    BuildContext context,
    AppLocalizations l10n,
    ForgotPasswordState state,
  ) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final loading = state is ForgotPasswordLoading;
    final failure = state is ForgotPasswordInitial ? state.failure : null;
    final locked = _isLocked(failure);

    return Form(
      key: _identifierFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.forgotPasswordTitle,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colors.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.forgotPasswordSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.secondaryText,
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _identifier,
            readOnly: loading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.username, AutofillHints.email],
            autocorrect: false,
            enableSuggestions: false,
            onFieldSubmitted: (_) => _submitIdentifier(),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) {
                return l10n.fieldRequired;
              }
              if (text.contains('@')) {
                return _emailPattern.hasMatch(text) ? null : l10n.invalidEmail;
              }
              return _phonePattern.hasMatch(_normalizedPhone())
                  ? null
                  : l10n.invalidPhone;
            },
            decoration: InputDecoration(
              hintText: l10n.loginIdentifier,
              prefixIcon: Icon(
                Icons.person_outline_rounded,
                color: colors.primary,
              ),
            ),
          ),
          _buildFailure(context, l10n, failure),
          const SizedBox(height: 24),
          LoginGradientButton(
            label: l10n.continueAction,
            loading: loading,
            onPressed: loading || locked ? null : _submitIdentifier,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: loading ? null : () => Navigator.of(context).maybePop(),
            style: TextButton.styleFrom(foregroundColor: colors.primary),
            child: Text(l10n.backToSignIn),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------- اختيار الجهة

  Widget _buildOptionsStep(
    BuildContext context,
    AppLocalizations l10n,
    ForgotPasswordOptionsReady state,
  ) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final locked = _isLocked(state.failure);
    final option = state.selectedOption;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.recoveryOptionsTitle,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: colors.primaryText,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.recoveryOptionsSubtitle(state.identifier),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.secondaryText,
          ),
        ),
        const SizedBox(height: 24),
        if (state.options.isEmpty)
          AuthErrorBanner(message: l10n.recoveryNoOptions)
        else
          for (final item in state.options) ...[
            _OptionTile(
              option: item,
              selected: item.id == state.selectedOptionId,
              enabled: !state.sending,
              onTap: () => context.read<ForgotPasswordBloc>().add(
                ForgotPasswordOptionSelected(item.id),
              ),
            ),
            const SizedBox(height: 10),
          ],
        _buildFailure(context, l10n, state.failure),
        const SizedBox(height: 14),
        LoginGradientButton(
          label: l10n.sendRecoveryCode,
          loading: state.sending,
          onPressed: option == null || state.sending || locked
              ? null
              : () => context.read<ForgotPasswordBloc>().add(
                  const ForgotPasswordCodeRequested(),
                ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: state.sending
              ? null
              : () => context.read<ForgotPasswordBloc>().add(
                  const ForgotPasswordEditRequested(),
                ),
          style: TextButton.styleFrom(foregroundColor: colors.secondaryText),
          child: Text(l10n.changeRecoveryMethod),
        ),
      ],
    );
  }

  // ------------------------------------------------ الرمز وكلمة المرور

  Widget _buildResetStep(
    BuildContext context,
    AppLocalizations l10n,
    ForgotPasswordState state,
  ) {
    final colors = context.colors;
    final theme = Theme.of(context);

    final RecoveryOption option;
    final Failure? failure;
    final bool submitting;
    final bool resending;
    switch (state) {
      case ForgotPasswordCodeSent():
        option = state.option;
        failure = state.failure;
        submitting = false;
        resending = state.resending;
      case ForgotPasswordSubmitting():
        option = state.option;
        failure = null;
        submitting = true;
        resending = false;
      default:
        return const SizedBox.shrink();
    }

    final isEmail = option.channel == RecoveryChannel.email;
    final locked = _isLocked(failure);
    final canResend = _secondsLeft <= 0 && !resending && !submitting && !locked;
    final message = failure == null
        ? null
        : switch (failure) {
            RateLimitedFailure() => null,
            ValidationFailure() ||
            UnauthorizedFailure() => l10n.errorInvalidCode,
            _ => failure.localized(l10n),
          };

    return Form(
      key: _resetFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.verifyTitle,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colors.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.recoveryCodeSentTo(option.masked),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.secondaryText,
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _code,
            readOnly: submitting,
            autofocus: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            maxLength: isEmail ? 6 : 16,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: isEmail
                ? [FilteringTextInputFormatter.digitsOnly]
                : null,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colors.primaryText,
              letterSpacing: 6,
              fontWeight: FontWeight.w600,
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) {
                return l10n.fieldRequired;
              }
              if (isEmail && text.length != 6) {
                return l10n.fieldInvalid;
              }
              return null;
            },
            decoration: InputDecoration(
              hintText: l10n.verificationCode,
              counterText: '',
            ),
          ),
          const SizedBox(height: AppSpacing.card),
          TextFormField(
            controller: _password,
            readOnly: submitting,
            obscureText: _obscure,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            autocorrect: false,
            enableSuggestions: false,
            validator: (value) =>
                (value == null || value.isEmpty) ? l10n.fieldRequired : null,
            decoration: InputDecoration(
              hintText: l10n.newPassword,
              prefixIcon: Icon(
                Icons.lock_outline_rounded,
                color: colors.primary,
              ),
              suffixIcon: IconButton(
                tooltip: _obscure ? l10n.showPassword : l10n.hidePassword,
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: colors.secondaryText,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.card),
          TextFormField(
            controller: _confirm,
            readOnly: submitting,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            onFieldSubmitted: (_) => _submitReset(),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return l10n.fieldRequired;
              }
              return value == _password.text ? null : l10n.passwordsMismatch;
            },
            decoration: InputDecoration(
              hintText: l10n.confirmPassword,
              prefixIcon: Icon(
                Icons.lock_outline_rounded,
                color: colors.primary,
              ),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.card),
            AuthErrorBanner(message: message),
          ],
          if (_isLocked(failure))
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.card),
              child: LockoutCountdown(
                retryAt: (failure! as RateLimitedFailure).retryAt,
                messageBuilder: l10n.tooManyRequestsFor,
                onExpired: () => setState(() {}),
              ),
            ),
          const SizedBox(height: 24),
          LoginGradientButton(
            label: l10n.resetPasswordAction,
            loading: submitting,
            onPressed: submitting || locked ? null : _submitReset,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: canResend
                ? () => context.read<ForgotPasswordBloc>().add(
                    const ForgotPasswordResendRequested(),
                  )
                : null,
            style: TextButton.styleFrom(foregroundColor: colors.primary),
            child: Text(
              _secondsLeft > 0 ? l10n.resendIn(_secondsLeft) : l10n.resendCode,
            ),
          ),
          TextButton(
            onPressed: submitting
                ? null
                : () => context.read<ForgotPasswordBloc>().add(
                    const ForgotPasswordEditRequested(),
                  ),
            style: TextButton.styleFrom(foregroundColor: colors.secondaryText),
            child: Text(l10n.changeRecoveryMethod),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- النجاح

  Widget _buildSuccessStep(
    BuildContext context,
    AppLocalizations l10n,
    ForgotPasswordCompleted state,
  ) {
    final colors = context.colors;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: colors.success.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, size: 40, color: colors.success),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.passwordResetSuccess,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: colors.primaryText,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.passwordResetSuccessBody,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.secondaryText,
          ),
        ),
        const SizedBox(height: 28),
        LoginGradientButton(
          label: l10n.backToSignIn,
          onPressed: () => Navigator.of(context).pop(state.identifier),
        ),
      ],
    );
  }

  // -------------------------------------------------------------- مشترك

  bool _isLocked(Failure? failure) {
    return failure is RateLimitedFailure &&
        failure.remainingAt(DateTime.now()) > Duration.zero;
  }

  Widget _buildFailure(
    BuildContext context,
    AppLocalizations l10n,
    Failure? failure,
  ) {
    if (failure == null) {
      return const SizedBox.shrink();
    }
    if (failure is RateLimitedFailure) {
      if (failure.remainingAt(DateTime.now()) <= Duration.zero) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.card),
        child: LockoutCountdown(
          retryAt: failure.retryAt,
          messageBuilder: l10n.tooManyRequestsFor,
          onExpired: () => setState(() {}),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.card),
      child: AuthErrorBanner(message: failure.localized(l10n)),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final RecoveryOption option;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    final (label, icon) = switch (option.channel) {
      RecoveryChannel.email => (
        l10n.recoveryOptionEmail,
        Icons.mail_outline_rounded,
      ),
      RecoveryChannel.whatsapp => (
        l10n.recoveryOptionWhatsapp,
        Icons.chat_outlined,
      ),
      RecoveryChannel.other => (l10n.recoveryOptionOther, Icons.sms_outlined),
    };

    return Material(
      color: selected ? colors.primary.withValues(alpha: 0.10) : colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(
          color: selected ? colors.primary : colors.border,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: colors.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      option.masked,
                      textDirection: TextDirection.ltr,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? colors.primary : colors.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        // BackButton يقلب السهم تلقائياً في RTL.
        BackButton(color: colors.primaryText, onPressed: onBack),
        const Spacer(),
        const hamza_appMark(height: 44),
      ],
    );
  }
}
