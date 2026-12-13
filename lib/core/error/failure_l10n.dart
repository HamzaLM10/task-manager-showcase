import '../../l10n/app_localizations.dart';
import 'failures.dart';

/// يحوّل نوع الـ Failure إلى نص مترجم. رسائل السيرفر (عربية فقط) لا تُعرض.
extension FailureL10n on Failure {
  String localized(AppLocalizations l10n) {
    return switch (this) {
      NetworkFailure() => l10n.errorNetwork,
      UnauthorizedFailure() => l10n.errorUnauthorized,
      ForbiddenFailure() => l10n.errorForbidden,
      NotFoundFailure() => l10n.errorNotFound,
      ValidationFailure() => l10n.errorValidation,
      ServerFailure() => l10n.errorServer,
      RateLimitedFailure() => l10n.errorRateLimited,
      UnknownFailure() => l10n.errorUnknown,
    };
  }
}
