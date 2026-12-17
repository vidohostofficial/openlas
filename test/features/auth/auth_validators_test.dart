import 'package:flutter_test/flutter_test.dart';
import 'package:openlas/features/auth/domain/auth_validators.dart';

void main() {
  test('email validation', () {
    expect(AuthValidators.email(''), FieldError.empty);
    expect(AuthValidators.email(null), FieldError.empty);
    expect(AuthValidators.email('not-an-email'), FieldError.emailInvalid);
    expect(AuthValidators.email('a@b'), FieldError.emailInvalid);
    expect(AuthValidators.email(' user@example.com '), isNull);
  });

  test('new password needs at least 8 characters', () {
    expect(AuthValidators.newPassword(''), FieldError.empty);
    expect(AuthValidators.newPassword('1234567'), FieldError.passwordTooShort);
    expect(AuthValidators.newPassword('12345678'), isNull);
  });

  test('confirm password must match', () {
    expect(AuthValidators.confirmPassword('', 'abc'), FieldError.empty);
    expect(
      AuthValidators.confirmPassword('abd', 'abc'),
      FieldError.passwordsMismatch,
    );
    expect(AuthValidators.confirmPassword('abc', 'abc'), isNull);
  });

  test('reset code is 6 to 10 digits', () {
    expect(AuthValidators.code(''), FieldError.empty);
    expect(AuthValidators.code('12ab56'), FieldError.codeInvalid);
    expect(AuthValidators.code('12345'), FieldError.codeInvalid);
    expect(AuthValidators.code('123456'), isNull);
  });
}
