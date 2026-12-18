import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openlas/features/auth/domain/auth_user.dart';
import 'package:openlas/features/profile/domain/goal_type.dart';
import 'package:openlas/features/profile/domain/unit_system.dart';
import 'package:openlas/features/profile/domain/user_profile.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_profile_repository.dart';
import '../../helpers/test_app.dart';

void main() {
  const user = AuthUser(id: 'user-1', email: 'a@b.com', isGuest: false);

  Future<void> openProfile(
    WidgetTester tester,
    FakeAuthRepository auth,
    FakeProfileRepository profile,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildTestApp(auth: auth, profile: profile));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.account_circle_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
  }

  testWidgets('opens from the account menu and shows saved values', (
    tester,
  ) async {
    final auth = FakeAuthRepository(user: user);
    final profile = FakeProfileRepository(
      profile: const UserProfile(
        goal: GoalType.loseWeight,
        heightCm: 180,
        weightKg: 75.5,
        units: UnitSystem.metric,
        languageCode: 'en',
        timezone: 'Asia/Kolkata',
      ),
    );
    addTearDown(auth.dispose);

    await openProfile(tester, auth, profile);

    expect(find.byKey(const Key('profile_screen')), findsOneWidget);
    expect(find.text('180'), findsOneWidget);
    expect(find.text('75.5'), findsOneWidget);
    expect(find.text('Lose weight'), findsOneWidget);
  });

  testWidgets('imperial users see feet, inches and pounds', (tester) async {
    final auth = FakeAuthRepository(user: user);
    final profile = FakeProfileRepository(
      profile: const UserProfile(
        goal: GoalType.stayFit,
        heightCm: 177.8,
        weightKg: 68,
        units: UnitSystem.imperial,
        languageCode: 'en',
        timezone: 'UTC',
      ),
    );
    addTearDown(auth.dispose);

    await openProfile(tester, auth, profile);

    expect(find.byKey(const Key('height_feet_field')), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('149.9'), findsOneWidget);
  });

  testWidgets('changing the goal and saving writes the new profile', (
    tester,
  ) async {
    final auth = FakeAuthRepository(user: user);
    final profile = FakeProfileRepository();
    addTearDown(auth.dispose);

    await openProfile(tester, auth, profile);

    await tester.tap(find.byKey(const Key('goal_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Build muscle').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('profile_save')));
    await tester.tap(find.byKey(const Key('profile_save')));
    await tester.pumpAndSettle();

    expect(profile.saved.single.goal, GoalType.buildMuscle);
    expect(find.byKey(const Key('home_screen')), findsOneWidget);
    expect(find.text('Profile saved'), findsOneWidget);
  });

  testWidgets('delete account explains it is coming soon', (tester) async {
    final auth = FakeAuthRepository(user: user);
    final profile = FakeProfileRepository();
    addTearDown(auth.dispose);

    await openProfile(tester, auth, profile);

    await tester.ensureVisible(find.byKey(const Key('delete_account_tile')));
    await tester.tap(find.byKey(const Key('delete_account_tile')));
    await tester.pumpAndSettle();

    expect(find.text('Account deletion is coming soon.'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Account deletion is coming soon.'), findsNothing);
  });

  testWidgets('sign out from the profile screen returns to login', (
    tester,
  ) async {
    final auth = FakeAuthRepository(user: user);
    final profile = FakeProfileRepository();
    addTearDown(auth.dispose);

    await openProfile(tester, auth, profile);

    await tester.ensureVisible(find.byKey(const Key('sign_out_tile')));
    await tester.tap(find.byKey(const Key('sign_out_tile')));
    await tester.pumpAndSettle();

    expect(auth.calls, contains('signOut'));
    expect(find.byKey(const Key('login_screen')), findsOneWidget);
  });
}
