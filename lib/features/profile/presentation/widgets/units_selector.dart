import 'package:flutter/material.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/features/profile/domain/unit_system.dart';

class UnitsSelector extends StatelessWidget {
  const UnitsSelector({
    required this.units,
    required this.onChanged,
    super.key,
  });

  final UnitSystem units;
  final ValueChanged<UnitSystem> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.units, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        SegmentedButton<UnitSystem>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment<UnitSystem>(
              value: UnitSystem.metric,
              label: Text(l10n.unitsMetric),
            ),
            ButtonSegment<UnitSystem>(
              value: UnitSystem.imperial,
              label: Text(l10n.unitsImperial),
            ),
          ],
          selected: <UnitSystem>{units},
          onSelectionChanged: (selection) => onChanged(selection.first),
        ),
      ],
    );
  }
}
