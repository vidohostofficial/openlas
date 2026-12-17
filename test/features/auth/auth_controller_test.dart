import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openlas/core/errors/failures.dart';
import 'package:openlas/features/auth/auth_providers.dart';
import 'package:openlas/features/auth/domain/auth_repository.dart';
import 'package:openlas/features/auth/presentation/auth_controller.dart';

import '../../helpers/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeAuthRepository();
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    addTearDown(repository.dispose);
  });

  test('signIn succeeds and signs the user in', () async {
    final ok = await container
        .read(authControllerProvider.notifier)
        .signIn('a@b.com', 'password1');

    expect(ok, isTrue);
    expect(container.read(authControllerProvider).failure, isNull);
    expect(container.read(authControllerProvider).isLoading, isFalse);
    expect(repository.currentUser?.email, 'a@b.com');
  });

  test('signIn failure is exposed and nobody is signed in', () async {
    repository.nextFailure = const AuthFailure('Invalid login credentials');

    final ok = await container
        .read(authControllerProvider.notifier)
        .signIn('a@b.com', 'wrong');

    expect(ok, isFalse);
    expect(
      container.read(authControllerProvider).failure,
      isA<AuthFailure>(),
    );
    expect(repository.currentUser, isNull);
  });

  test('guest sign in creates a guest user', () async {
    final ok = await container
        .read(authControllerProvider.notifier)
        .signInAsGuest();

    expect(ok, isTrue);
    expect(repository.currentUser?.isGuest, isTrue);
  });

  test('upgrading a guest keeps one user but makes it a normal account',
      () async {
    final controller = container.read(authControllerProvider.notifier);
    await controller.signInAsGuest();

    final ok = await controller.upgradeGuest('a@b.com', 'password1');

    expect(ok, isTrue);
    expect(repository.currentUser?.isGuest, isFalse);
    expect(repository.currentUser?.email, 'a@b.com');
  });

  test('signUp reports the outcome', () async {
    final outcome = await container
        .read(authControllerProvider.notifier)
        .signUp('a@b.com', 'password1');

    expect(outcome, SignUpOutcome.signedIn);
  });

  test('signOut clears the user', () async {
    final controller = container.read(authControllerProvider.notifier);
    await controller.signIn('a@b.com', 'password1');

    final ok = await controller.signOut();

    expect(ok, isTrue);
    expect(repository.currentUser, isNull);
  });

  test('clearError resets the failure', () async {
    repository.nextFailure = const AuthFailure('nope');
    final controller = container.read(authControllerProvider.notifier);
    await controller.signIn('a@b.com', 'x');

    controller.clearError();

    expect(container.read(authControllerProvider).failure, isNull);
  });
}
