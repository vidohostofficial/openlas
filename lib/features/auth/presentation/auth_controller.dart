import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlas/core/errors/app_result.dart';
import 'package:openlas/core/errors/failures.dart';
import 'package:openlas/features/auth/auth_providers.dart';
import 'package:openlas/features/auth/domain/auth_repository.dart';

class AuthActionState {
  const AuthActionState({this.isLoading = false, this.failure});

  final bool isLoading;
  final Failure? failure;
}

/// Runs auth actions and exposes loading / error state to the screens.
class AuthController extends Notifier<AuthActionState> {
  @override
  AuthActionState build() => const AuthActionState();

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  void clearError() {
    if (state.failure != null || state.isLoading) {
      state = const AuthActionState();
    }
  }

  Future<bool> _run<T>(Future<AppResult<T>> Function() action) async {
    state = const AuthActionState(isLoading: true);
    final result = await action();
    return result.fold<bool>(
      (failure) {
        state = AuthActionState(failure: failure);
        return false;
      },
      (_) {
        state = const AuthActionState();
        return true;
      },
    );
  }

  Future<bool> signIn(String email, String password) {
    return _run(() => _repository.signIn(email: email, password: password));
  }

  Future<SignUpOutcome?> signUp(String email, String password) async {
    state = const AuthActionState(isLoading: true);
    final result = await _repository.signUp(email: email, password: password);
    return result.fold<SignUpOutcome?>(
      (failure) {
        state = AuthActionState(failure: failure);
        return null;
      },
      (outcome) {
        state = const AuthActionState();
        return outcome;
      },
    );
  }

  Future<bool> signInAsGuest() => _run(_repository.signInAsGuest);

  Future<bool> upgradeGuest(String email, String password) {
    return _run(
      () => _repository.upgradeGuest(email: email, password: password),
    );
  }

  Future<bool> signOut() => _run(_repository.signOut);

  Future<bool> requestPasswordReset(String email) {
    return _run(() => _repository.requestPasswordReset(email));
  }

  Future<bool> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return _run(
      () => _repository.resetPasswordWithCode(
        email: email,
        code: code,
        newPassword: newPassword,
      ),
    );
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthActionState>(AuthController.new);
