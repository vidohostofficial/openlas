import 'package:fpdart/fpdart.dart';
import 'package:openlas/core/errors/app_result.dart';
import 'package:openlas/features/auth/domain/auth_user.dart';

enum SignUpOutcome { signedIn, confirmationRequired }

abstract interface class AuthRepository {
  AuthUser? get currentUser;

  Stream<AuthUser?> authStateChanges();

  Future<AppResult<SignUpOutcome>> signUp({
    required String email,
    required String password,
  });

  Future<AppResult<AuthUser>> signIn({
    required String email,
    required String password,
  });

  Future<AppResult<AuthUser>> signInAsGuest();

  /// Turns the current guest into a normal account, keeping all its data.
  Future<AppResult<AuthUser>> upgradeGuest({
    required String email,
    required String password,
  });

  Future<AppResult<Unit>> signOut();

  /// Sends a one-time code to the email address.
  Future<AppResult<Unit>> requestPasswordReset(String email);

  /// Checks the emailed code, then sets the new password.
  Future<AppResult<Unit>> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  });
}
