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
import '../../domain/entities/registration_draft.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/registration_bloc.dart';
import '../bloc/registration_event.dart';
import '../bloc/registration_state.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/login_gradient_button.dart';

/// أقل مدة قبل السماح بإعادة إرسال الكود (ثوانٍ).
const int _resendCooldownSeconds = 60;

final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
final RegExp _phonePattern = RegExp(r'^\+?[0-9]{7,20}$');

class RegistrationPage extends StatelessWidget {
  const RegistrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RegistrationBloc>(
      create: (_) => GetIt.I<RegistrationBloc>(),
      child: const _RegistrationView(),
    );
  }
}

class _RegistrationView extends StatefulWidget {
  const _RegistrationView();

  @override
  State<_RegistrationView> createState() => _RegistrationViewState();
}

class _RegistrationViewState extends State<_RegistrationView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _codeFormKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _company = TextEditingController();
  final TextEditingController _companyEn = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  final TextEditingController _code = TextEditingController();

  RegistrationChannel _channel = RegistrationChannel.email;
  TeamSizeRange _teamSize = TeamSizeRange.upToFive;
  bool _obscure = true;

  Timer? _timer;
  int _secondsLeft = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _name.dispose();
    _company.dispose();
    _companyEn.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    _code.dispose();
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

  void _submitForm() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    final isEmail = _channel == RegistrationChannel.email;
    final companyEn = _companyEn.text.trim();
    context.read<RegistrationBloc>().add(
      RegistrationSubmitted(
        RegistrationDraft(
          channel: _channel,
          managerName: _name.text.trim(),
          companyName: _company.text.trim(),
          companyNameEn: companyEn.isEmpty ? null : companyEn,
          email: isEmail ? _email.text.trim() : null,
          phone: isEmail ? null : _normalizedPhone(),
          password: _password.text,
          teamSize: _teamSize,
        ),
      ),
    );
  }

  String _normalizedPhone() => _phone.text.replaceAll(RegExp(r'[\s\-]'), '');

  void _submitCode() {
    final form = _codeFormKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<RegistrationBloc>().add(
      RegistrationCodeSubmitted(_code.text),
    );
  }

  void _onStateChanged(BuildContext context, RegistrationState state) {
    if (state is RegistrationCompleted) {
      // الدخول التلقائي بنفس البيانات: AuthBloc يتحقق من الدور ويحفظ الـ tokens،
      // ثم يبدّل AuthGate الشاشة للرئيسية. نغلق صفحة التسجيل أولاً.
      context.read<AuthBloc>().add(
        AuthLoginSubmitted(
          identifier: state.identifier,
          password: state.password,
        ),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    if (state is RegistrationCodeRequired) {
      _code.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return BlocConsumer<RegistrationBloc, RegistrationState>(
      listenWhen: (previous, current) =>
          current is RegistrationCompleted ||
          (current is RegistrationCodeRequired &&
              previous is RegistrationSubmitting) ||
          (current is RegistrationCodeRequired &&
              previous is RegistrationCodeRequired &&
              current.resentCount != previous.resentCount),
      listener: (context, state) {
        if (state is RegistrationCodeRequired) {
          final resent = state.resentCount > 0;
          _startCooldown();
          if (resent) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.codeResent)));
          }
        }
        _onStateChanged(context, state);
      },
      builder: (context, state) {
        final inCodeStep =
            state is RegistrationCodeRequired ||
            state is RegistrationVerifying;
        return PopScope(
          canPop: !inCodeStep,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && state is RegistrationCodeRequired) {
              context.read<RegistrationBloc>().add(
                const RegistrationEditRequested(),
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
                        _Header(
                          onBack: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(height: 24),
                        if (inCodeStep)
                          _buildCodeStep(context, l10n, state)
                        else
                          _buildFormStep(context, l10n, state),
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

  // ---------------------------------------------------------------- النموذج

  Widget _buildFormStep(
    BuildContext context,
    AppLocalizations l10n,
    RegistrationState state,
  ) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final submitting = state is RegistrationSubmitting;
    final failure = state is RegistrationInitial ? state.failure : null;
    final rejected = failure is ValidationFailure
        ? failure.fieldErrors.keys.toSet()
        : const <String>{};
    final isEmail = _channel == RegistrationChannel.email;

    String? serverError(String key) =>
        rejected.contains(key) ? l10n.fieldInvalid : null;

    String? requiredField(String? value) =>
        (value == null || value.trim().isEmpty) ? l10n.fieldRequired : null;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.createAccount,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colors.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.createAccountSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.secondaryText,
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _name,
            readOnly: submitting,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
            validator: requiredField,
            decoration: InputDecoration(
              hintText: l10n.managerName,
              errorText: serverError('manager_name'),
              prefixIcon: Icon(Icons.person_outline_rounded,
                  color: colors.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.card),
          TextFormField(
            controller: _company,
            readOnly: submitting,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.organizationName],
            validator: requiredField,
            decoration: InputDecoration(
              hintText: l10n.companyName,
              errorText: serverError('company_name'),
              prefixIcon: Icon(Icons.business_outlined, color: colors.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.card),
          TextFormField(
            controller: _companyEn,
            readOnly: submitting,
            textInputAction: TextInputAction.next,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              hintText: l10n.companyNameEn,
              errorText: serverError('company_name_en'),
              prefixIcon: Icon(Icons.translate_rounded, color: colors.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.card),
          DropdownButtonFormField<TeamSizeRange>(
            value: _teamSize,
            isExpanded: true,
            onChanged: submitting
                ? null
                : (value) {
                    if (value != null) {
                      setState(() => _teamSize = value);
                    }
                  },
            items: [
              for (final size in TeamSizeRange.values)
                DropdownMenuItem(
                  value: size,
                  child: Text(_teamSizeLabel(l10n, size)),
                ),
            ],
            decoration: InputDecoration(
              hintText: l10n.teamSize,
              prefixIcon: Icon(Icons.groups_outlined, color: colors.primary),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.verifyVia,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.secondaryText,
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<RegistrationChannel>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: RegistrationChannel.email,
                label: Text(l10n.channelEmail),
                icon: const Icon(Icons.mail_outline_rounded),
              ),
              ButtonSegment(
                value: RegistrationChannel.whatsapp,
                label: Text(l10n.channelWhatsapp),
                icon: const Icon(Icons.chat_outlined),
              ),
            ],
            selected: {_channel},
            onSelectionChanged: submitting
                ? null
                : (selection) => setState(() => _channel = selection.first),
          ),
          const SizedBox(height: AppSpacing.card),
          if (isEmail)
            TextFormField(
              controller: _email,
              readOnly: submitting,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              enableSuggestions: false,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.fieldRequired;
                }
                return _emailPattern.hasMatch(value.trim())
                    ? null
                    : l10n.invalidEmail;
              },
              decoration: InputDecoration(
                hintText: l10n.emailAddress,
                errorText: serverError('work_email'),
                prefixIcon: Icon(Icons.mail_outline_rounded,
                    color: colors.primary),
              ),
            )
          else
            TextFormField(
              controller: _phone,
              readOnly: submitting,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              textDirection: TextDirection.ltr,
              autofillHints: const [AutofillHints.telephoneNumber],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.fieldRequired;
                }
                final normalized = value.replaceAll(RegExp(r'[\s\-]'), '');
                return _phonePattern.hasMatch(normalized)
                    ? null
                    : l10n.invalidPhone;
              },
              decoration: InputDecoration(
                hintText: l10n.phoneNumber,
                errorText: serverError('phone'),
                prefixIcon: Icon(Icons.phone_outlined, color: colors.primary),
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
              hintText: l10n.password,
              errorText: serverError('password'),
              prefixIcon: Icon(Icons.lock_outline_rounded,
                  color: colors.primary),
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
            onFieldSubmitted: (_) => _submitForm(),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return l10n.fieldRequired;
              }
              return value == _password.text ? null : l10n.passwordsMismatch;
            },
            decoration: InputDecoration(
              hintText: l10n.confirmPassword,
              prefixIcon: Icon(Icons.lock_outline_rounded,
                  color: colors.primary),
            ),
          ),
          if (failure != null) ...[
            const SizedBox(height: AppSpacing.card),
            AuthErrorBanner(message: failure.localized(l10n)),
          ],
          const SizedBox(height: 24),
          LoginGradientButton(
            label: l10n.createAccount,
            loading: submitting,
            onPressed: _submitForm,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.alreadyHaveAccount,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.secondaryText,
                ),
              ),
              TextButton(
                onPressed: submitting
                    ? null
                    : () => Navigator.of(context).maybePop(),
                style: TextButton.styleFrom(
                  foregroundColor: colors.primary,
                  textStyle: const TextStyle(fontWeight: FontWeight.w600),
                ),
                child: Text(l10n.signIn),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _teamSizeLabel(AppLocalizations l10n, TeamSizeRange size) {
    return switch (size) {
      TeamSizeRange.upToFive => l10n.teamSize1to5,
      TeamSizeRange.sixToTwenty => l10n.teamSize6to20,
      TeamSizeRange.twentyOneToFifty => l10n.teamSize21to50,
      TeamSizeRange.fiftyOneToHundred => l10n.teamSize51to100,
      TeamSizeRange.overHundred => l10n.teamSize101plus,
    };
  }

  // ------------------------------------------------------------- كود التحقق

  Widget _buildCodeStep(
    BuildContext context,
    AppLocalizations l10n,
    RegistrationState state,
  ) {
    final colors = context.colors;
    final theme = Theme.of(context);

    final RegistrationDraft draft;
    final Failure? failure;
    final bool verifying;
    final bool resending;
    switch (state) {
      case RegistrationCodeRequired():
        draft = state.draft;
        failure = state.failure;
        verifying = false;
        resending = state.resending;
      case RegistrationVerifying():
        draft = state.draft;
        failure = null;
        verifying = true;
        resending = false;
      default:
        return const SizedBox.shrink();
    }

    final isEmail = draft.channel == RegistrationChannel.email;
    final subtitle = isEmail
        ? l10n.verifySubtitleEmail(draft.email ?? '')
        : l10n.verifySubtitleWhatsapp(draft.phone ?? '');
    final canResend = _secondsLeft <= 0 && !resending && !verifying;

    final shownFailure = failure;
    final String? message = shownFailure == null
        ? null
        : switch (shownFailure) {
            ValidationFailure() ||
            UnauthorizedFailure() => l10n.errorInvalidCode,
            _ => shownFailure.localized(l10n),
          };

    return Form(
      key: _codeFormKey,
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
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.secondaryText,
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _code,
            readOnly: verifying,
            autofocus: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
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
            onFieldSubmitted: (_) => _submitCode(),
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
          if (message != null) ...[
            const SizedBox(height: AppSpacing.card),
            AuthErrorBanner(message: message),
          ],
          const SizedBox(height: 24),
          LoginGradientButton(
            label: l10n.verify,
            loading: verifying,
            onPressed: _submitCode,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: canResend
                ? () => context.read<RegistrationBloc>().add(
                    const RegistrationResendRequested(),
                  )
                : null,
            style: TextButton.styleFrom(foregroundColor: colors.primary),
            child: Text(
              _secondsLeft > 0
                  ? l10n.resendIn(_secondsLeft)
                  : l10n.resendCode,
            ),
          ),
          TextButton(
            onPressed: verifying
                ? null
                : () => context.read<RegistrationBloc>().add(
                    const RegistrationEditRequested(),
                  ),
            style: TextButton.styleFrom(
              foregroundColor: colors.secondaryText,
            ),
            child: Text(l10n.editDetails),
          ),
        ],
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
