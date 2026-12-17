import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:openlas/core/errors/app_result.dart';
import 'package:openlas/core/errors/failures.dart';
import 'package:openlas/features/auth/domain/auth_repository.dart';
import 'package:openlas/features/auth/domain/auth_user.dart';

/// In-memory stand-in for the Supabase repository, used by tests.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUser? user}) : _user = user;

  AuthUser? _user;
  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();

  /// When set, every action fails with this failure.
  Failure? nextFailure;

  final List<String> calls = <String>[];

  void _setUser(AuthUser? user) {
    _user = user;
    _controller.add(user);
  }

  Future<AppResult<AuthUser>> _login(
    String call, {
    required bool guest,
    String? email,
  }) async {
    calls.add(call);
    final failure = nextFailure;
    if (failure != null) return Left<Failure, AuthUser>(failure);
    final user = AuthUser(id: 'user-1', email: email, isGuest: guest);
    _setUser(user);
    return Right<Failure, AuthUser>(user);
  }

  Future<AppResult<Unit>> _simple(String call) async {
    calls.add(call);
    final failure = nextFailure;
    if (failure != null) return Left<Failure, Unit>(failure);
    return const Right<Failure, Unit>(unit);
  }

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> authStateChanges() => _controller.stream;

  @override
  Future<AppResult<SignUpOutcome>> signUp({
    required String email,
    required String password,
  }) async {
    calls.add('signUp');
    final failure = nextFailure;
    if (failure != null) return Left<Failure, SignUpOutcome>(failure);
    _setUser(AuthUser(id: 'user-1', email: email, isGuest: false));
    return const Right<Failure, SignUpOutcome>(SignUpOutcome.signedIn);
  }

  @override
  Future<AppResult<AuthUser>> signIn({
    required String email,
    required String password,
  }) => _login('signIn', guest: false, email: email);

  @override
  Future<AppResult<AuthUser>> signInAsGuest() =>
      _login('signInAsGuest', guest: true);

  @override
  Future<AppResult<AuthUser>> upgradeGuest({
    required String email,
    required String password,
  }) => _login('upgradeGuest', guest: false, email: email);

  @override
  Future<AppResult<Unit>> signOut() async {
    final result = await _simple('signOut');
    final succeeded = result.fold<bool>((_) => false, (_) => true);
    if (succeeded) _setUser(null);
    return result;
  }

  @override
  Future<AppResult<Unit>> requestPasswordReset(String email) =>
      _simple('requestPasswordReset');

  @override
  Future<AppResult<Unit>> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  }) => _simple('resetPasswordWithCode');

  Future<void> dispose() => _controller.close();
}
