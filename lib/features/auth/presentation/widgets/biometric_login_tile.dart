import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/auth/biometric_auth_service.dart';
import '../../../../core/auth/biometric_login_store.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/auth_bloc.dart';

/// بطاقة "فتح التطبيق بالبصمة" في تبويب المزيد. التفعيل يتطلب تحققاً حيوياً
/// أولاً، لأن المستخدم يجلس أمام تطبيق مفتوح وقد يكون الجهاز بين يدَي غيره.
class BiometricLoginTile extends StatefulWidget {
  const BiometricLoginTile({super.key});

  @override
  State<BiometricLoginTile> createState() => _BiometricLoginTileState();
}

class _BiometricLoginTileState extends State<BiometricLoginTile> {
  bool _loading = true;
  bool _available = false;
  bool _enabled = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final available = await GetIt.I<BiometricAuthService>().isAvailable();
    final enabled = await GetIt.I<BiometricLoginStore>().isEnabled();
    if (!mounted) {
      return;
    }
    setState(() {
      _available = available;
      _enabled = enabled;
      _loading = false;
    });
  }

  String _currentIdentifier() {
    final state = context.read<AuthBloc>().state;
    if (state is AuthAuthenticated) {
      return state.session.user.email ?? '';
    }
    return '';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggle(bool value) async {
    if (_busy) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final store = GetIt.I<BiometricLoginStore>();

    if (!value) {
      try {
        await store.optOut();
        if (mounted) {
          setState(() => _enabled = false);
        }
      } catch (_) {
        _showMessage(l10n.biometricEnableFailed);
      }
      return;
    }

    setState(() => _busy = true);
    final result = await GetIt.I<BiometricAuthService>().authenticate(
      reason: l10n.biometricConfirmToEnable,
    );
    if (!mounted) {
      return;
    }
    switch (result) {
      case BiometricAuthResult.success:
        try {
          await store.enable(_currentIdentifier());
          if (mounted) {
            setState(() => _enabled = true);
          }
        } catch (_) {
          _showMessage(l10n.biometricEnableFailed);
        }
      case BiometricAuthResult.cancelled:
        break;
      case BiometricAuthResult.unavailable:
        _showMessage(l10n.biometricUnavailable);
      case BiometricAuthResult.lockedOut:
        _showMessage(l10n.biometricLockedOut);
      case BiometricAuthResult.failed:
        _showMessage(l10n.biometricEnableFailed);
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        side: BorderSide(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(Icons.fingerprint_rounded, color: colors.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.biometricTitle, style: textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    _available
                        ? l10n.biometricMoreSubtitle
                        : l10n.biometricUnavailable,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (_loading)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.primary,
                ),
              )
            else
              Switch.adaptive(
                value: _enabled,
                onChanged: _available && !_busy ? _toggle : null,
              ),
          ],
        ),
      ),
    );
  }
}
