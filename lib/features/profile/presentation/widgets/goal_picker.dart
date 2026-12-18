import 'package:flutter/material.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/features/profile/domain/goal_type.dart';
import 'package:openlas/features/profile/presentation/profile_ui_helpers.dart';

class GoalPicker extends StatelessWidget {
  const GoalPicker({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final GoalType? selected;
  final ValueChanged<GoalType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        for (final goal in GoalType.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              key: Key('goal_${goal.dbValue}'),
              selected: goal == selected,
              leading: Icon(goalIcon(goal)),
              title: Text(goalLabel(l10n, goal)),
              trailing: goal == selected
                  ? const Icon(Icons.check_circle)
                  : null,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: goal == selected
                      ? scheme.primary
                      : scheme.outlineVariant,
                ),
              ),
              onTap: () => onChanged(goal),
            ),
          ),
      ],
    );
  }
}
