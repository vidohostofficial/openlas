import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openlas/app.dart';

void main() {
  testWidgets('shows 5 bottom tabs and can switch tabs', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: OpenlasApp()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.byKey(const Key('home_screen')), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('habits_screen')), findsOneWidget);
  });

  testWidgets('language menu switches the UI to Hindi', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: OpenlasApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();

    expect(find.text('आदतें'), findsOneWidget);
  });
}
