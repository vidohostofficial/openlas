enum FieldError {
  empty,
  emailInvalid,
  passwordTooShort,
  passwordsMismatch,
  codeInvalid,
}

abstract final class AuthValidators {
  static const int minPasswordLength = 8;

  static FieldError? notEmpty(String? value) {
    return (value == null || value.trim().isEmpty) ? FieldError.empty : null;
  }

  static FieldError? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return FieldError.empty;
    final looksValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);
    return looksValid ? null : FieldError.emailInvalid;
  }

  static FieldError? newPassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return FieldError.empty;
    if (text.length < minPasswordLength) return FieldError.passwordTooShort;
    return null;
  }

  static FieldError? confirmPassword(String? value, String password) {
    final text = value ?? '';
    if (text.isEmpty) return FieldError.empty;
    return text == password ? null : FieldError.passwordsMismatch;
  }

  static FieldError? code(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return FieldError.empty;
    return RegExp(r'^\d{6,10}$').hasMatch(text) ? null : FieldError.codeInvalid;
  }
}
