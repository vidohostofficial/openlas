import 'package:fpdart/fpdart.dart';
import 'package:openlas/core/errors/app_result.dart';
import 'package:openlas/core/errors/failures.dart';
import 'package:openlas/features/auth/domain/auth_repository.dart';
import 'package:openlas/features/auth/domain/auth_user.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supa;

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final supa.SupabaseClient _client;

  supa.GoTrueClient get _auth => _client.auth;

  AuthUser? _map(supa.User? user) {
    if (user == null) return null;
    final email = user.email;
    return AuthUser(
      id: user.id,
      email: (email == null || email.isEmpty) ? null : email,
      isGuest: user.isAnonymous,
    );
  }

  Future<AppResult<T>> _run<T>(Future<AppResult<T>> Function() action) async {
    try {
      return await action();
    } on supa.AuthException catch (error) {
      return Left<Failure, T>(AuthFailure(error.message));
    } catch (error) {
      return Left<Failure, T>(UnknownFailure(error.toString()));
    }
  }

  @override
  AuthUser? get currentUser => _map(_auth.currentUser);

  @override
  Stream<AuthUser?> authStateChanges() {
    return _auth.onAuthStateChange.map((state) => _map(state.session?.user));
  }

  @override
  Future<AppResult<SignUpOutcome>> signUp({
    required String email,
    required String password,
  }) {
    return _run<SignUpOutcome>(() async {
      final response = await _auth.signUp(
        email: email.trim(),
        password: password,
      );
      final outcome = response.session != null
          ? SignUpOutcome.signedIn
          : SignUpOutcome.confirmationRequired;
      return Right<Failure, SignUpOutcome>(outcome);
    });
  }

  @override
  Future<AppResult<AuthUser>> signIn({
    required String email,
    required String password,
  }) {
    return _run<AuthUser>(() async {
      final response = await _auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = _map(response.user);
      if (user == null) {
        return const Left<Failure, AuthUser>(AuthFailure('Sign in failed'));
      }
      return Right<Failure, AuthUser>(user);
    });
  }

  @override
  Future<AppResult<AuthUser>> signInAsGuest() {
    return _run<AuthUser>(() async {
      final response = await _auth.signInAnonymously();
      final user = _map(response.user);
      if (user == null) {
        return const Left<Failure, AuthUser>(
          AuthFailure('Guest sign in failed'),
        );
      }
      return Right<Failure, AuthUser>(user);
    });
  }

  @override
  Future<AppResult<AuthUser>> upgradeGuest({
    required String email,
    required String password,
  }) {
    return _run<AuthUser>(() async {
      final response = await _auth.updateUser(
        supa.UserAttributes(email: email.trim(), password: password),
      );
      final user = _map(response.user);
      if (user == null) {
        return const Left<Failure, AuthUser>(
          AuthFailure('Could not create the account'),
        );
      }
      return Right<Failure, AuthUser>(user);
    });
  }

  @override
  Future<AppResult<Unit>> signOut() {
    return _run<Unit>(() async {
      await _auth.signOut();
      return const Right<Failure, Unit>(unit);
    });
  }

  @override
  Future<AppResult<Unit>> requestPasswordReset(String email) {
    return _run<Unit>(() async {
      await _auth.resetPasswordForEmail(email.trim());
      return const Right<Failure, Unit>(unit);
    });
  }

  @override
  Future<AppResult<Unit>> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return _run<Unit>(() async {
      await _auth.verifyOTP(
        email: email.trim(),
        token: code.trim(),
        type: supa.OtpType.recovery,
      );
      await _auth.updateUser(supa.UserAttributes(password: newPassword));
      return const Right<Failure, Unit>(unit);
    });
  }
}
