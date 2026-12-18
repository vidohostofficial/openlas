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
      'account': 'Account',
      'guestLabel': 'Guest',
      'signOut': 'Sign out',
      'signOutAnyway': 'Sign out anyway',
      'cancel': 'Cancel',
      'leaveGuestTitle': 'Leave guest mode?',
      'leaveGuestBody': 'Your data is saved only for this guest session. If you sign out now, it will be lost. Create an account first to keep it.',
      'loginTitle': 'Welcome back',
      'email': 'Email',
      'password': 'Password',
      'confirmPassword': 'Confirm password',
      'logIn': 'Log in',
      'forgotPassword': 'Forgot password?',
      'noAccount': 'New here? Create an account',
      'continueAsGuest': 'Continue as guest',
      'signUpTitle': 'Create your account',
      'signUp': 'Sign up',
      'haveAccount': 'Already have an account? Log in',
      'checkEmailToConfirm': 'Account created. Please check your email to confirm it, then log in.',
      'resetPasswordTitle': 'Reset password',
      'sendCode': 'Send code',
      'codeSentInfo': 'We sent a code to your email. Enter it below with a new password.',
      'code': 'Code',
      'newPassword': 'New password',
      'setNewPassword': 'Set new password',
      'backToLogin': 'Back to log in',
      'upgradeTitle': 'Keep your data',
      'upgradeBody': 'Create an account to save your progress and use it on any device.',
      'upgradeAccount': 'Create account',
      'accountCreated': 'Account created',
      'errorRequired': 'This field is required',
      'errorEmailInvalid': 'Enter a valid email',
      'errorPasswordShort': 'Use at least 8 characters',
      'errorPasswordMismatch': 'Passwords do not match',
      'errorCodeInvalid': 'Enter the code from your email',
      'errorGeneric': 'Something went wrong. Please try again.',
      'onboardingGoalTitle': 'What is your main goal?',
      'onboardingGoalSubtitle': 'Pick one. You can change it later in your profile.',
      'goalLoseWeight': 'Lose weight',
      'goalBuildMuscle': 'Build muscle',
      'goalStayFit': 'Stay fit and active',
      'goalBuildHabits': 'Build better habits',
      'goalBeProductive': 'Be more productive',
      'onboardingBodyTitle': 'About you',
      'onboardingBodySubtitle': 'Optional. We use this to track your progress. BMI is only a screening indicator, not a diagnosis.',
      'units': 'Units',
      'unitsMetric': 'Metric',
      'unitsImperial': 'Imperial',
      'heightCm': 'Height (cm)',
      'heightFeet': 'Height (ft)',
      'heightInches': 'Inches',
      'weightKg': 'Weight (kg)',
      'weightLb': 'Weight (lb)',
      'onboardingPrefsTitle': 'Language and time zone',
      'onboardingPrefsSubtitle': 'We detected your time zone automatically. Change it if it is wrong.',
      'timezone': 'Time zone',
      'stepOf': 'Step {current} of {total}',
      'next': 'Next',
      'back': 'Back',
      'skip': 'Skip',
      'finish': 'Finish',
      'save': 'Save',
      'profileSaved': 'Profile saved',
      'profile': 'Profile',
      'goalLabel': 'Main goal',
      'deleteAccount': 'Delete account',
      'deleteAccountSoonTitle': 'Delete account',
      'deleteAccountSoonBody': 'Account deletion is coming soon.',
      'ok': 'OK',
      'errorNumber': 'Enter a valid number',
      'errorHeightRange': 'Enter a realistic height',
      'errorWeightRange': 'Enter a realistic weight',
      'retry': 'Try again',
      'profileLoadFailed': 'Could not load your profile.',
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
      'account': 'खाता',
      'guestLabel': 'अतिथि',
      'signOut': 'साइन आउट',
      'signOutAnyway': 'फिर भी साइन आउट करें',
      'cancel': 'रद्द करें',
      'leaveGuestTitle': 'अतिथि मोड छोड़ें?',
      'leaveGuestBody': 'आपका डेटा केवल इस अतिथि सत्र के लिए सहेजा गया है। अभी साइन आउट करने पर वह खो जाएगा। उसे रखने के लिए पहले खाता बनाएँ।',
      'loginTitle': 'वापसी पर स्वागत है',
      'email': 'ईमेल',
      'password': 'पासवर्ड',
      'confirmPassword': 'पासवर्ड की पुष्टि करें',
      'logIn': 'लॉग इन करें',
      'forgotPassword': 'पासवर्ड भूल गए?',
      'noAccount': 'नए हैं? खाता बनाएँ',
      'continueAsGuest': 'अतिथि के रूप में जारी रखें',
      'signUpTitle': 'अपना खाता बनाएँ',
      'signUp': 'साइन अप करें',
      'haveAccount': 'पहले से खाता है? लॉग इन करें',
      'checkEmailToConfirm': 'खाता बन गया। कृपया ईमेल देखकर उसे कन्फ़र्म करें, फिर लॉग इन करें।',
      'resetPasswordTitle': 'पासवर्ड रीसेट करें',
      'sendCode': 'कोड भेजें',
      'codeSentInfo': 'हमने आपके ईमेल पर एक कोड भेजा है। उसे नए पासवर्ड के साथ नीचे दर्ज करें।',
      'code': 'कोड',
      'newPassword': 'नया पासवर्ड',
      'setNewPassword': 'नया पासवर्ड सेट करें',
      'backToLogin': 'लॉग इन पर वापस जाएँ',
      'upgradeTitle': 'अपना डेटा सुरक्षित रखें',
      'upgradeBody': 'अपनी प्रगति सहेजने और किसी भी डिवाइस पर इस्तेमाल करने के लिए खाता बनाएँ।',
      'upgradeAccount': 'खाता बनाएँ',
      'accountCreated': 'खाता बन गया',
      'errorRequired': 'यह फ़ील्ड आवश्यक है',
      'errorEmailInvalid': 'सही ईमेल दर्ज करें',
      'errorPasswordShort': 'कम से कम 8 अक्षर रखें',
      'errorPasswordMismatch': 'पासवर्ड मेल नहीं खाते',
      'errorCodeInvalid': 'ईमेल में आया कोड दर्ज करें',
      'errorGeneric': 'कुछ गलत हो गया। कृपया फिर कोशिश करें।',
      'onboardingGoalTitle': 'आपका मुख्य लक्ष्य क्या है?',
      'onboardingGoalSubtitle': 'कोई एक चुनें। आप इसे बाद में प्रोफ़ाइल में बदल सकते हैं।',
      'goalLoseWeight': 'वज़न कम करना',
      'goalBuildMuscle': 'मांसपेशियां बनाना',
      'goalStayFit': 'फ़िट और सक्रिय रहना',
      'goalBuildHabits': 'बेहतर आदतें बनाना',
      'goalBeProductive': 'ज़्यादा प्रोडक्टिव बनना',
      'onboardingBodyTitle': 'आपके बारे में',
      'onboardingBodySubtitle': 'वैकल्पिक। इसका उपयोग आपकी प्रगति देखने के लिए होता है। BMI केवल एक स्क्रीनिंग संकेतक है, निदान नहीं।',
      'units': 'इकाइयां',
      'unitsMetric': 'मीट्रिक',
      'unitsImperial': 'इम्पीरियल',
      'heightCm': 'ऊंचाई (सेमी)',
      'heightFeet': 'ऊंचाई (फ़ुट)',
      'heightInches': 'इंच',
      'weightKg': 'वज़न (किग्रा)',
      'weightLb': 'वज़न (पाउंड)',
      'onboardingPrefsTitle': 'भाषा और समय क्षेत्र',
      'onboardingPrefsSubtitle': 'हमने आपका समय क्षेत्र अपने आप पहचाना है। गलत हो तो बदल लें।',
      'timezone': 'समय क्षेत्र',
      'stepOf': 'चरण {current} / {total}',
      'next': 'आगे',
      'back': 'पीछे',
      'skip': 'छोड़ें',
      'finish': 'पूरा करें',
      'save': 'सहेजें',
      'profileSaved': 'प्रोफ़ाइल सहेज ली गई',
      'profile': 'प्रोफ़ाइल',
      'goalLabel': 'मुख्य लक्ष्य',
      'deleteAccount': 'अकाउंट हटाएं',
      'deleteAccountSoonTitle': 'अकाउंट हटाएं',
      'deleteAccountSoonBody': 'अकाउंट हटाने की सुविधा जल्द आ रही है।',
      'ok': 'ठीक है',
      'errorNumber': 'सही संख्या दर्ज करें',
      'errorHeightRange': 'सही ऊंचाई दर्ज करें',
      'errorWeightRange': 'सही वज़न दर्ज करें',
      'retry': 'फिर कोशिश करें',
      'profileLoadFailed': 'आपकी प्रोफ़ाइल लोड नहीं हो सकी।',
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
  String get account => _t('account');
  String get guestLabel => _t('guestLabel');
  String get signOut => _t('signOut');
  String get signOutAnyway => _t('signOutAnyway');
  String get cancel => _t('cancel');
  String get leaveGuestTitle => _t('leaveGuestTitle');
  String get leaveGuestBody => _t('leaveGuestBody');
  String get loginTitle => _t('loginTitle');
  String get email => _t('email');
  String get password => _t('password');
  String get confirmPassword => _t('confirmPassword');
  String get logIn => _t('logIn');
  String get forgotPassword => _t('forgotPassword');
  String get noAccount => _t('noAccount');
  String get continueAsGuest => _t('continueAsGuest');
  String get signUpTitle => _t('signUpTitle');
  String get signUp => _t('signUp');
  String get haveAccount => _t('haveAccount');
  String get checkEmailToConfirm => _t('checkEmailToConfirm');
  String get resetPasswordTitle => _t('resetPasswordTitle');
  String get sendCode => _t('sendCode');
  String get codeSentInfo => _t('codeSentInfo');
  String get code => _t('code');
  String get newPassword => _t('newPassword');
  String get setNewPassword => _t('setNewPassword');
  String get backToLogin => _t('backToLogin');
  String get upgradeTitle => _t('upgradeTitle');
  String get upgradeBody => _t('upgradeBody');
  String get upgradeAccount => _t('upgradeAccount');
  String get accountCreated => _t('accountCreated');
  String get errorRequired => _t('errorRequired');
  String get errorEmailInvalid => _t('errorEmailInvalid');
  String get errorPasswordShort => _t('errorPasswordShort');
  String get errorPasswordMismatch => _t('errorPasswordMismatch');
  String get errorCodeInvalid => _t('errorCodeInvalid');
  String get errorGeneric => _t('errorGeneric');
  String get onboardingGoalTitle => _t('onboardingGoalTitle');
  String get onboardingGoalSubtitle => _t('onboardingGoalSubtitle');
  String get goalLoseWeight => _t('goalLoseWeight');
  String get goalBuildMuscle => _t('goalBuildMuscle');
  String get goalStayFit => _t('goalStayFit');
  String get goalBuildHabits => _t('goalBuildHabits');
  String get goalBeProductive => _t('goalBeProductive');
  String get onboardingBodyTitle => _t('onboardingBodyTitle');
  String get onboardingBodySubtitle => _t('onboardingBodySubtitle');
  String get units => _t('units');
  String get unitsMetric => _t('unitsMetric');
  String get unitsImperial => _t('unitsImperial');
  String get heightCm => _t('heightCm');
  String get heightFeet => _t('heightFeet');
  String get heightInches => _t('heightInches');
  String get weightKg => _t('weightKg');
  String get weightLb => _t('weightLb');
  String get onboardingPrefsTitle => _t('onboardingPrefsTitle');
  String get onboardingPrefsSubtitle => _t('onboardingPrefsSubtitle');
  String get timezone => _t('timezone');
  String get next => _t('next');
  String get back => _t('back');
  String get skip => _t('skip');
  String get finish => _t('finish');
  String get save => _t('save');
  String get profileSaved => _t('profileSaved');
  String get profile => _t('profile');
  String get goalLabel => _t('goalLabel');
  String get deleteAccount => _t('deleteAccount');
  String get deleteAccountSoonTitle => _t('deleteAccountSoonTitle');
  String get deleteAccountSoonBody => _t('deleteAccountSoonBody');
  String get ok => _t('ok');
  String get errorNumber => _t('errorNumber');
  String get errorHeightRange => _t('errorHeightRange');
  String get errorWeightRange => _t('errorWeightRange');
  String get retry => _t('retry');
  String get profileLoadFailed => _t('profileLoadFailed');

  String stepOf(int current, int total) {
    return _t('stepOf')
        .replaceAll('{current}', current.toString())
        .replaceAll('{total}', total.toString());
  }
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
