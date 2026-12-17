import 'package:flutter/material.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/shared/widgets/placeholder_scaffold.dart';

class AiAssistantScreen extends StatelessWidget {
  const AiAssistantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderScaffold(
      key: const Key('ai_assistant_screen'),
      title: l10n.navAssistant,
      subtitle: l10n.assistantSubtitle,
      icon: Icons.auto_awesome_outlined,
    );
  }
}
