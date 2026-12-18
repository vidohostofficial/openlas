import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openlas/core/errors/failures.dart';
import 'package:openlas/features/auth/domain/auth_user.dart';
import 'package:openlas/features/profile/domain/goal_type.dart';
import 'package:openlas/features/profile/domain/unit_system.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_profile_repository.dart';
import '../../helpers/test_app.dart';

void main() {
  const user = AuthUser(id: 'user-1', email: 'a@b.com', isGuest: false);

  Future<void> openOnboarding(
    WidgetTester tester,
    FakeAuthRepository auth,
    FakeProfileRepository profile,
  ) async {
    await tester.pumpWidget(buildTestApp(auth: auth, profile: profile));
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('a user without a goal is sent to onboarding', (tester) async {
    final auth = FakeAuthRepository(user: user);
    final profile = FakeProfileRepository(hasGoal: false);
    addTearDown(auth.dispose);

    await openOnboarding(tester, auth, profile);

    expect(find.byKey(const Key('onboarding_screen')), findsOneWidget);
    expect(find.byKey(const Key('home_screen')), findsNothing);
    expect(find.text('Step 1 of 3'), findsOneWidget);
  });

  testWidgets('a user with a goal goes straight to Home', (tester) async {
    final auth = FakeAuthRepository(user: user);
    final profile = FakeProfileRepository();
    addTearDown(auth.dispose);

    await openOnboarding(tester, auth, profile);

    expect(find.byKey(const Key('home_screen')), findsOneWidget);
    expect(find.byKey(const Key('onboarding_screen')), findsNothing);
  });

  testWidgets('the goal is required: Next is disabled until one is picked', (
    tester,
  ) async {
    final auth = FakeAuthRepository(user: user);
    final profile = FakeProfileRepository(hasGoal: false);
    addTearDown(auth.dispose);

    await openOnboarding(tester, auth, profile);

    final next = find.byKey(const Key('onboarding_next'));
    expect(tester.widget<FilledButton>(next).onPressed, isNull);

    await tester.tap(find.text('Lose weight'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(next).onPressed, isNotNull);
  });

  testWidgets('skipping both optional steps saves only goal and defaults', (
    tester,
  ) async {
    final auth = FakeAuthRepository(user: user);
    final profile = FakeProfileRepository(hasGoal: false);
    addTearDown(auth.dispose);

    await openOnboarding(tester, auth, profile);
    await tester.tap(find.text('Stay fit and active'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'onboarding_next');
    await tapKey(tester, 'onboarding_skip');
    await tapKey(tester, 'onboarding_skip');

    final saved = profile.saved.single;
    expect(saved.goal, GoalType.stayFit);
    expect(saved.heightCm, isNull);
    expect(saved.weightKg, isNull);
    expect(saved.units, UnitSystem.metric);
    expect(saved.timezone, 'Asia/Kolkata');
    expect(saved.languageCode, 'en');
    expect(find.byKey(const Key('home_screen')), findsOneWidget);
  });

  testWidgets('metric values are saved as entered', (tester) async {
    final auth = FakeAuthRepository(user: user);
    final profile = FakeProfileRepository(hasGoal: false);
    addTearDown(auth.dispose);

    await openOnboarding(tester, auth, profile);
    await tester.tap(find.text('Build muscle'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'onboarding_next');

    await tester.enterText(find.byKey(const Key('height_cm_field')), '172');
    await tester.enterText(find.byKey(const Key('weight_field')), '68.5');
    await tapKey(tester, 'onboarding_next');
    await tapKey(tester, 'onboarding_next');

    final saved = profile.saved.single;
    expect(saved.goal, GoalType.buildMuscle);
    expect(saved.heightCm, 172);
    expect(saved.weightKg, 68.5);
    expect(saved.units, UnitSystem.metric);
    expect(find.byKey(const Key('home_screen')), findsOneWidget);
  });

  testWidgets('imperial values are converted to metric before saving', (
    tester,
  ) async {
    final auth = FakeAuthRepository(user: user);
    final profile = FakeProfileRepository(hasGoal: false);
    addTearDown(auth.dispose);

    await openOnboarding(tester, auth, profile);
    await tester.tap(find.text('Build better habits'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'onboarding_next');

    await tester.tap(find.text('Imperial'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('height_feet_field')), '5');
    await tester.enterText(find.byKey(const Key('height_inches_field')), '10');
    await tester.enterText(find.byKey(const Key('weight_field')), '150');
    await tapKey(tester, 'onboarding_next');
    await tapKey(tester, 'onboarding_next');

    final saved = profile.saved.single;
    expect(saved.units, UnitSystem.imperial);
    expect(saved.heightCm, 177.8);
    expect(saved.weightKg, 68.0);
  });

  testWidgets('an unrealistic height blocks Next with an error', (
    tester,
  ) async {
    final auth = FakeAuthRepository(user: user);
    final profile = FakeProfileRepository(hasGoal: false);
    addTearDown(auth.dispose);

    await openOnboarding(tester, auth, profile);
    await tester.tap(find.text('Lose weight'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'onboarding_next');

    await tester.enterText(find.byKey(const Key('height_cm_field')), '10');
    await tapKey(tester, 'onboarding_next');

    expect(find.text('Enter a realistic height'), findsOneWidget);
    expect(find.text('Step 2 of 3'), findsOneWidget);
    expect(profile.saved, isEmpty);
  });

  testWidgets('a save error is shown and the user stays on onboarding', (
    tester,
  ) async {
    final auth = FakeAuthRepository(user: user);
    final profile = FakeProfileRepository(hasGoal: false);
    addTearDown(auth.dispose);

    await openOnboarding(tester, auth, profile);
    await tester.tap(find.text('Lose weight'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'onboarding_next');
    await tapKey(tester, 'onboarding_skip');

    profile.nextFailure = const AuthFailure('boom');
    await tapKey(tester, 'onboarding_next');

    expect(find.text('boom'), findsOneWidget);
    expect(find.byKey(const Key('onboarding_screen')), findsOneWidget);
    expect(find.byKey(const Key('home_screen')), findsNothing);
  });

  testWidgets('if the onboarding check fails the user is not trapped', (
    tester,
  ) async {
    final auth = FakeAuthRepository(user: user);
    final profile = FakeProfileRepository(hasGoal: false)
      ..nextFailure = const AuthFailure('offline');
    addTearDown(auth.dispose);

    await openOnboarding(tester, auth, profile);

    expect(find.byKey(const Key('home_screen')), findsOneWidget);
  });
}
