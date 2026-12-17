import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openlas/app.dart';
import 'package:openlas/features/auth/auth_providers.dart';
import 'package:openlas/features/auth/domain/auth_user.dart';

import 'helpers/fake_auth_repository.dart';

Widget _app(FakeAuthRepository repository) {
  return ProviderScope(
    overrides: [authRepositoryProvider.overrideWithValue(repository)],
    child: const OpenlasApp(),
  );
}

void main() {
  const signedIn = AuthUser(id: 'user-1', email: 'a@b.com', isGuest: false);

  testWidgets('shows 5 bottom tabs and can switch tabs', (tester) async {
    final repository = FakeAuthRepository(user: signedIn);
    addTearDown(repository.dispose);

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.byKey(const Key('home_screen')), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('habits_screen')), findsOneWidget);
  });

  testWidgets('language menu switches the UI to Hindi', (tester) async {
    final repository = FakeAuthRepository(user: signedIn);
    addTearDown(repository.dispose);

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();

    expect(find.text('आदतें'), findsOneWidget);
  });
}
