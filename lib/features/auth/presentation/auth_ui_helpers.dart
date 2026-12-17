import 'package:openlas/core/errors/failures.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/features/auth/domain/auth_validators.dart';

String? fieldErrorText(AppLocalizations l10n, FieldError? error) {
  return switch (error) {
    null => null,
    FieldError.empty => l10n.errorRequired,
    FieldError.emailInvalid => l10n.errorEmailInvalid,
    FieldError.passwordTooShort => l10n.errorPasswordShort,
    FieldError.passwordsMismatch => l10n.errorPasswordMismatch,
    FieldError.codeInvalid => l10n.errorCodeInvalid,
  };
}

/// Server messages (English) are shown for auth errors; everything else gets a
/// generic translated message.
String failureText(AppLocalizations l10n, Failure failure) {
  return switch (failure) {
    AuthFailure(:final message) => message,
    _ => l10n.errorGeneric,
  };
}
