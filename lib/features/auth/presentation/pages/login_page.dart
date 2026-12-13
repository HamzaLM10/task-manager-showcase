import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:task_manager/core/widgets/hamzaApp_mark.dart';

import '../../../../core/auth/biometric_auth_service.dart';
import '../../../../core/error/failure_l10n.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/language_picker.dart';
import '../../../../core/widgets/hamza_app_mark.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/lockout_countdown.dart';
import '../widgets/login_backdrop_painter.dart';
import '../widgets/login_gradient_button.dart';
import 'forgot_password_page.dart';
import 'registration_page.dart';

const String _buildingDark = 'assets/images/login_building_dark.jpg';
const String _buildingLight = 'assets/images/login_building_light.jpg';

/// أقل ارتفاع للوحة الشاشة. الشاشات الأقصر تتمرر بدل أن تتداخل العناصر.
const double _minCanvasHeight = 860;

/// ارتفاع إضافي يُحجز عند ظهور رسالة الخطأ أو العدّاد التنازلي.
const double _bannerExtra = 68;

/// ارتفاع إضافي يُحجز للوحة البصمة التي تظهر في حالة القفل.
const double _lockedExtra = 230;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.onForgotPassword});

  /// إن مُرِّر يُستخدم بدل الانتقال الافتراضي إلى صفحة الاستعادة
  /// (مفيد في الاختبارات). الزر يظهر دائماً.
  final VoidCallback? onForgotPassword;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifier = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  bool _obscure = true;

  bool _biometricAvailable = false;
  bool _autoPrompted = false;
  bool _authenticating = false;

  @override
  void initState() {
    super.initState();
    final initial = context.read<AuthBloc>().state;
    if (initial is AuthBiometricLocked && initial.identifier.isNotEmpty) {
      _identifier.text = initial.identifier;
    }
    _loadBiometricSupport();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.read<AuthBloc>().state is AuthBiometricLocked) {
        _autoPrompt();
      }
    });
  }

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _loadBiometricSupport() async {
    final available = await GetIt.I<BiometricAuthService>().isAvailable();
    if (!mounted) {
      return;
    }
    setState(() {
      _biometricAvailable = available;
    });
  }

  void _autoPrompt() {
    if (_autoPrompted) {
      return;
    }
    _autoPrompted = true;
    unawaited(_authenticate());
  }

  /// يفتح حوار النظام ثم يطلب من الـ Bloc استعادة الجلسة عند النجاح.
  /// فشل البصمة لا يغيّر حالة المصادقة: المستخدم يبقى قادراً على استخدام
  /// كلمة المرور.
  Future<void> _authenticate() async {
    if (_authenticating) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    setState(() => _authenticating = true);
    final result = await GetIt.I<BiometricAuthService>().authenticate(
      reason: l10n.biometricPromptReason,
    );
    if (!mounted) {
      return;
    }
    setState(() => _authenticating = false);
    switch (result) {
      case BiometricAuthResult.success:
        context.read<AuthBloc>().add(const AuthBiometricLoginRequested());
      case BiometricAuthResult.cancelled:
        break;
      case BiometricAuthResult.unavailable:
        _showMessage(l10n.biometricUnavailable);
      case BiometricAuthResult.lockedOut:
        _showMessage(l10n.biometricLockedOut);
      case BiometricAuthResult.failed:
        _showMessage(l10n.biometricFailed);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
      AuthLoginSubmitted(
        identifier: _identifier.text,
        password: _password.text,
      ),
    );
  }

  Future<void> _openForgotPassword() async {
    try {
      final identifier = await Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          fullscreenDialog: true,
          builder: (_) => const ForgotPasswordPage(),
        ),
      );
      if (identifier != null && identifier.isNotEmpty && mounted) {
        setState(() => _identifier.text = identifier);
      }
    } catch (error) {
      if (mounted) {
        _showMessage(AppLocalizations.of(context)!.errorUnknown);
      }
    }
  }

  void _onStateChanged(AuthState state) {
    if (state is! AuthBiometricLocked) {
      return;
    }
    // لا نكتب فوق معرّف أدخله المستخدم بنفسه؛ التعبئة المسبقة فقط عندما
    // يكون الحقل فارغاً (أول دخول لحالة القفل).
    if (_identifier.text.isEmpty && state.identifier.isNotEmpty) {
      _identifier.text = state.identifier;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _autoPrompt();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: colors.background,
      body: BlocConsumer<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            current is AuthBiometricLocked && previous is! AuthBiometricLocked,
        listener: (context, state) => _onStateChanged(state),
        builder: (context, state) {
          final submitting = state is AuthSubmitting;
          final checking = state is AuthBiometricChecking;
          final biometricLocked = state is AuthBiometricLocked;
          final retryAt = _lockedUntil(state);
          final message = _messageFor(l10n, state);
          final extra =
              (message != null ? _bannerExtra : 0) +
              (retryAt != null ? _bannerExtra : 0) +
              (biometricLocked ? _lockedExtra : 0);

          return LayoutBuilder(
            builder: (context, constraints) {
              final canvasHeight = math.max(
                constraints.maxHeight,
                _minCanvasHeight + extra,
              );
              final keyboard = MediaQuery.viewInsetsOf(context).bottom;
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(bottom: keyboard),
                child: SizedBox(
                  width: constraints.maxWidth,
                  height: canvasHeight,
                  child: _buildCanvas(
                    context,
                    l10n: l10n,
                    width: constraints.maxWidth,
                    height: canvasHeight,
                    submitting: submitting,
                    checking: checking,
                    biometricLocked: biometricLocked,
                    biometricBusy: checking || _authenticating,
                    biometricIdentifier: biometricLocked
                        ? state.identifier
                        : '',
                    retryAt: retryAt,
                    message: message,
                    onBiometric: _authenticate,
                    onExpired: () => setState(() {}),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCanvas(
    BuildContext context, {
    required AppLocalizations l10n,
    required double width,
    required double height,
    required bool submitting,
    required bool checking,
    required bool biometricLocked,
    required bool biometricBusy,
    required String biometricIdentifier,
    required DateTime? retryAt,
    required String? message,
    required VoidCallback onBiometric,
    required VoidCallback onExpired,
  }) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final topInset = MediaQuery.paddingOf(context).top;

    final logoTop = math.max(height * 0.145, topInset + 24);
    final markHeight = (height * 0.085).clamp(56.0, 76.0);

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: LoginBackdropPainter(
              colors: colors,
              isDark: isDark,
              isRtl: isRtl,
              foreground: false,
            ),
          ),
        ),
        PositionedDirectional(
          end: 0,
          top: height * 0.10,
          width: width * 0.52,
          child: _BuildingImage(isDark: isDark, isRtl: isRtl),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: LoginBackdropPainter(
              colors: colors,
              isDark: isDark,
              isRtl: isRtl,
              foreground: true,
            ),
          ),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: logoTop),
                hamza_appLogo(height: markHeight),
                SizedBox(height: height * 0.07),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: l10n.welcomeBack),
                      const TextSpan(text: ' 👋'),
                    ],
                  ),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: colors.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.signInSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
                SizedBox(height: height * 0.085),
                _buildForm(
                  context,
                  l10n: l10n,
                  submitting: submitting,
                  checking: checking,
                  biometricLocked: biometricLocked,
                  biometricBusy: biometricBusy,
                  biometricIdentifier: biometricIdentifier,
                  retryAt: retryAt,
                  message: message,
                  onBiometric: onBiometric,
                  onExpired: onExpired,
                ),
                // مساحة ثابتة قبل التذييل تمنع overflow في الشاشات القصيرة.
                const SizedBox(height: 24),
                _SecureFooter(label: l10n.secureAndTrusted),
                SizedBox(height: height * 0.08),
              ],
            ),
          ),
        ),
        // زر اللغة آخر الـ Stack حتى يكون فوق الموجات والصورة ويُضغط.
        PositionedDirectional(
          top: topInset + 12,
          end: AppSpacing.screen,
          child: const LanguagePillButton(),
        ),
      ],
    );
  }

  Widget _buildForm(
    BuildContext context, {
    required AppLocalizations l10n,
    required bool submitting,
    required bool checking,
    required bool biometricLocked,
    required bool biometricBusy,
    required String biometricIdentifier,
    required DateTime? retryAt,
    required String? message,
    required VoidCallback onBiometric,
    required VoidCallback onExpired,
  }) {
    final colors = context.colors;
    final locked = retryAt != null;

    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (biometricLocked) ...[
              _BiometricPanel(
                identifier: biometricIdentifier,
                busy: biometricBusy,
                onTap: onBiometric,
              ),
              const SizedBox(height: AppSpacing.card),
              _OrDivider(label: l10n.orUsePassword),
              const SizedBox(height: AppSpacing.card),
            ],
            TextFormField(
              controller: _identifier,
              readOnly: submitting || checking,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [
                AutofillHints.username,
                AutofillHints.email,
              ],
              autocorrect: false,
              enableSuggestions: false,
              onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? l10n.fieldRequired
                  : null,
              decoration: InputDecoration(
                hintText: l10n.loginIdentifier,
                prefixIcon: Icon(
                  Icons.mail_outline_rounded,
                  color: colors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.card),
            TextFormField(
              controller: _password,
              focusNode: _passwordFocus,
              readOnly: submitting || checking,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              autocorrect: false,
              enableSuggestions: false,
              onFieldSubmitted: (_) => locked ? null : _submit(),
              validator: (value) =>
                  (value == null || value.isEmpty) ? l10n.fieldRequired : null,
              decoration: InputDecoration(
                hintText: l10n.password,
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
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Semantics(
                button: true,
                link: true,
                label: l10n.forgotPassword,
                child: InkWell(
                  onTap: submitting || checking
                      ? null
                      : (widget.onForgotPassword ?? _openForgotPassword),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l10n.forgotPassword,
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (message != null) ...[
              AuthErrorBanner(message: message),
              const SizedBox(height: AppSpacing.card),
            ],
            if (retryAt != null) ...[
              LockoutCountdown(
                retryAt: retryAt,
                messageBuilder: l10n.accountLockedFor,
                onExpired: onExpired,
              ),
              const SizedBox(height: AppSpacing.card),
            ],
            if (_biometricAvailable && !biometricLocked)
              _BiometricLink(
                busy: biometricBusy,
                onTap: submitting || checking ? null : onBiometric,
              ),
            const SizedBox(height: 8),
            LoginGradientButton(
              label: l10n.signIn,
              loading: submitting,
              onPressed: locked || checking ? null : _submit,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.noAccountYet,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.secondaryText),
                ),
                TextButton(
                  onPressed: submitting || checking
                      ? null
                      : () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const RegistrationPage(),
                          ),
                        ),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.primary,
                    textStyle: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  child: Text(l10n.createAccount),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// أحدث RateLimitedFailure في الحالة، إن كانت المدة لم تنته بعد.
DateTime? _lockedUntil(AuthState state) {
  final failure = switch (state) {
    AuthUnauthenticated(:final failure) => failure,
    AuthBiometricLocked(:final failure) => failure,
    _ => null,
  };
  if (failure is! RateLimitedFailure) {
    return null;
  }
  return failure.remainingAt(DateTime.now()) > Duration.zero
      ? failure.retryAt
      : null;
}

String? _messageFor(AppLocalizations l10n, AuthState state) {
  final failure = switch (state) {
    AuthUnauthenticated(:final failure) => failure,
    AuthBiometricLocked(:final failure) => failure,
    _ => null,
  };
  if (failure == null) {
    return state is AuthUnauthenticated && state.sessionExpired
        ? l10n.errorUnauthorized
        : null;
  }
  // القفل يُعرض بعدّاد تنازلي بدل نص ثابت.
  if (failure is RateLimitedFailure) {
    return null;
  }
  return switch (failure) {
    UnauthorizedFailure() ||
    ValidationFailure() => l10n.errorInvalidCredentials,
    ForbiddenFailure(:final serverMessage) =>
      (serverMessage == null || serverMessage.isEmpty)
          ? l10n.errorManagerOnly
          : l10n.errorAccountDisabled,
    _ => failure.localized(l10n),
  };
}

/// لوحة تظهر أعلى النموذج عندما تكون البصمة مفعّلة والجلسة مقفلة.
class _BiometricPanel extends StatelessWidget {
  const _BiometricPanel({
    required this.identifier,
    required this.busy,
    required this.onTap,
  });

  final String identifier;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Icon(Icons.fingerprint_rounded, size: 40, color: colors.primary),
          const SizedBox(height: 8),
          Text(
            l10n.biometricUnlockTitle,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(
              color: colors.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (identifier.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              identifier,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: busy ? null : onTap,
              icon: busy
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.primary,
                      ),
                    )
                  : const Icon(Icons.fingerprint_rounded, size: 22),
              label: Text(l10n.biometricLogin),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.primary,
                side: BorderSide(color: colors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(child: Divider(color: colors.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.secondaryText),
          ),
        ),
        Expanded(child: Divider(color: colors.border)),
      ],
    );
  }
}

/// رابط فعلي يبدأ التحقق الحيوي مباشرة، بدلاً من عرض مفتاح تشغيل/إيقاف.
class _BiometricLink extends StatelessWidget {
  const _BiometricLink({required this.busy, required this.onTap});

  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        button: true,
        link: true,
        label: l10n.biometricLogin,
        child: InkWell(
          onTap: busy ? null : onTap,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (busy)
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.primary,
                    ),
                  )
                else
                  Icon(
                    Icons.fingerprint_rounded,
                    size: 20,
                    color: colors.primary,
                  ),
                const SizedBox(width: 8),
                Text(
                  l10n.biometricLogin,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SecureFooter extends StatelessWidget {
  const _SecureFooter({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final line = Expanded(child: Container(height: 1, color: colors.border));
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.verified_user_outlined,
                size: 18,
                color: colors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.primaryText),
              ),
            ],
          ),
        ),
        line,
      ],
    );
  }
}

/// صورة المبنى مع تلاشي الحواف (يسار وأعلى) لتندمج مع خلفية الثيم.
/// في RTL تُقلب الصورة أفقياً لتبقى بجهة نهاية الشاشة.
class _BuildingImage extends StatelessWidget {
  const _BuildingImage({required this.isDark, required this.isRtl});

  final bool isDark;
  final bool isRtl;

  @override
  Widget build(BuildContext context) {
    Widget image = Image.asset(
      isDark ? _buildingDark : _buildingLight,
      fit: BoxFit.fitWidth,
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
    );
    image = _fade(
      image,
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      stop: 0.65,
    );
    image = _fade(
      image,
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stop: 0.32,
    );
    return Transform.flip(flipX: isRtl, child: image);
  }

  Widget _fade(
    Widget child, {
    required Alignment begin,
    required Alignment end,
    required double stop,
  }) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: begin,
        end: end,
        // ثلاث نقاط لتدرج ناعم (easing) بدل خط حاد عند حافة الصورة.
        colors: const [Colors.transparent, Color(0x55000000), Colors.black],
        stops: [0, stop * 0.55, stop],
      ).createShader(bounds),
      child: child,
    );
  }
}
