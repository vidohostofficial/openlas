import 'package:flutter/material.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/shared/widgets/placeholder_scaffold.dart';

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderScaffold(
      key: const Key('workout_screen'),
      title: l10n.navWorkout,
      subtitle: l10n.workoutSubtitle,
      icon: Icons.fitness_center_outlined,
    );
  }
}
