import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Simple hand-written localization (English + Hindi).
/// To add a language: add its code to [supportedLocales] and a full map in
/// [_strings]. The test in test/core/l10n_test.dart fails if any key is missing.
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = [Locale('en'), Locale('hi')];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final result = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    assert(result != null, 'AppLocalizations not found in context');
    return result!;
  }

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'appName': 'Openlas',
      'navHome': 'Home',
      'navWorkout': 'Workout',
      'navHabits': 'Habits',
      'navCalendar': 'Calendar',
      'navAssistant': 'Assistant',
      'comingSoon': 'Coming soon',
      'homeSubtitle': 'Your daily dashboard will appear here.',
      'workoutSubtitle': 'Workouts and exercise library.',
      'habitsSubtitle': 'Build habits and track streaks.',
      'calendarSubtitle': 'Your unified calendar.',
      'assistantSubtitle': 'Your AI personal assistant.',
      'language': 'Language',
      'languageSystem': 'System default',
      'languageEnglish': 'English',
      'languageHindi': 'हिन्दी',
    },
    'hi': {
      'appName': 'ओपनलास',
      'navHome': 'होम',
      'navWorkout': 'वर्कआउट',
      'navHabits': 'आदतें',
      'navCalendar': 'कैलेंडर',
      'navAssistant': 'असिस्टेंट',
      'comingSoon': 'जल्द आ रहा है',
      'homeSubtitle': 'आपका दैनिक डैशबोर्ड यहाँ दिखेगा।',
      'workoutSubtitle': 'वर्कआउट और एक्सरसाइज़ लाइब्रेरी।',
      'habitsSubtitle': 'आदतें बनाएँ और स्ट्रीक ट्रैक करें।',
      'calendarSubtitle': 'आपका एकीकृत कैलेंडर।',
      'assistantSubtitle': 'आपका एआई पर्सनल असिस्टेंट।',
      'language': 'भाषा',
      'languageSystem': 'सिस्टम डिफ़ॉल्ट',
      'languageEnglish': 'English',
      'languageHindi': 'हिन्दी',
    },
  };

  /// Exposed only so tests can check that all languages have all keys.
  @visibleForTesting
  static Map<String, Map<String, String>> get debugStrings => _strings;

  String _t(String key) =>
      _strings[locale.languageCode]?[key] ?? _strings['en']![key] ?? key;

  String get appName => _t('appName');
  String get navHome => _t('navHome');
  String get navWorkout => _t('navWorkout');
  String get navHabits => _t('navHabits');
  String get navCalendar => _t('navCalendar');
  String get navAssistant => _t('navAssistant');
  String get comingSoon => _t('comingSoon');
  String get homeSubtitle => _t('homeSubtitle');
  String get workoutSubtitle => _t('workoutSubtitle');
  String get habitsSubtitle => _t('habitsSubtitle');
  String get calendarSubtitle => _t('calendarSubtitle');
  String get assistantSubtitle => _t('assistantSubtitle');
  String get language => _t('language');
  String get languageSystem => _t('languageSystem');
  String get languageEnglish => _t('languageEnglish');
  String get languageHindi => _t('languageHindi');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture<AppLocalizations>(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
