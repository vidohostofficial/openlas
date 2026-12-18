import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/test_app.dart';

void main() {
  testWidgets('signed-out users land on the login screen', (tester) async {
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);

    await tester.pumpWidget(buildTestApp(auth: repository));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login_screen')), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNothing);
  });

  testWidgets('empty login form shows validation errors', (tester) async {
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);

    await tester.pumpWidget(buildTestApp(auth: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email'), findsNothing);
    expect(find.text('This field is required'), findsNWidgets(2));
    expect(repository.calls, isEmpty);
  });

  testWidgets('continue as guest opens the app', (tester) async {
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);

    await tester.pumpWidget(buildTestApp(auth: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();

    expect(repository.calls, contains('signInAsGuest'));
    expect(find.byKey(const Key('home_screen')), findsOneWidget);
  });

  testWidgets('login screen can switch to sign up', (tester) async {
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);

    await tester.pumpWidget(buildTestApp(auth: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('New here? Create an account'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sign_up_screen')), findsOneWidget);
  });
}
