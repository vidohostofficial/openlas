import 'package:flutter/material.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/shared/widgets/placeholder_scaffold.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderScaffold(
      key: const Key('habits_screen'),
      title: l10n.navHabits,
      subtitle: l10n.habitsSubtitle,
      icon: Icons.check_circle_outline,
    );
  }
}
