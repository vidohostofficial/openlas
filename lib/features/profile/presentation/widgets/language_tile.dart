import 'package:flutter/material.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/shared/widgets/language_menu_button.dart';

/// Shows the current language; the trailing button is the app's existing
/// language switcher (it changes the UI language immediately).
class LanguageTile extends StatelessWidget {
  const LanguageTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isHindi = Localizations.localeOf(context).languageCode == 'hi';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.language),
      subtitle: Text(isHindi ? l10n.languageHindi : l10n.languageEnglish),
      trailing: const LanguageMenuButton(),
    );
  }
}
