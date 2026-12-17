import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openlas/core/l10n/app_localizations.dart';

void main() {
  test('every language has exactly the same keys as English', () {
    final strings = AppLocalizations.debugStrings;
    final englishKeys = strings['en']!.keys.toSet();

    for (final locale in AppLocalizations.supportedLocales) {
      final map = strings[locale.languageCode];
      expect(map, isNotNull, reason: 'No strings for ${locale.languageCode}');
      expect(
        map!.keys.toSet(),
        englishKeys,
        reason: 'Keys differ for ${locale.languageCode}',
      );
    }
  });

  test('Hindi navigation labels are translated', () {
    const hindi = AppLocalizations(Locale('hi'));
    expect(hindi.navHome, 'होम');
    expect(hindi.navHabits, 'आदतें');
  });
}
