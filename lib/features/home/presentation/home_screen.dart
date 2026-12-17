import 'package:flutter/material.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/features/auth/presentation/widgets/account_menu_button.dart';
import 'package:openlas/shared/widgets/language_menu_button.dart';
import 'package:openlas/shared/widgets/placeholder_scaffold.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderScaffold(
      key: const Key('home_screen'),
      title: l10n.navHome,
      subtitle: l10n.homeSubtitle,
      icon: Icons.home_outlined,
      actions: const [AccountMenuButton(), LanguageMenuButton()],
    );
  }
}
