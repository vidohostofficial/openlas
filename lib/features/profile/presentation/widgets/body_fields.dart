import 'package:flutter/material.dart';
import 'package:openlas/core/l10n/app_localizations.dart';
import 'package:openlas/features/profile/domain/profile_validators.dart';
import 'package:openlas/features/profile/domain/unit_system.dart';
import 'package:openlas/features/profile/presentation/profile_ui_helpers.dart';

/// Text controllers for height/weight, shared by onboarding and Profile.
class BodyFormControllers {
  final TextEditingController height = TextEditingController();
  final TextEditingController feet = TextEditingController();
  final TextEditingController inches = TextEditingController();
  final TextEditingController weight = TextEditingController();

  void dispose() {
    height.dispose();
    feet.dispose();
    inches.dispose();
    weight.dispose();
  }

  void clear() {
    height.clear();
    feet.clear();
    inches.clear();
    weight.clear();
  }

  /// Fills the fields from metric values, shown in [units].
  void fillFrom({
    required UnitSystem units,
    double? heightCm,
    double? weightKg,
  }) {
    clear();
    if (heightCm != null) {
      if (units == UnitSystem.metric) {
        height.text = formatNumber(heightCm);
      } else {
        final converted = UnitConversions.feetInchesFromCm(heightCm);
        feet.text = converted.feet.toString();
        inches.text = converted.inches.toString();
      }
    }
    if (weightKg != null) {
      weight.text = formatNumber(
        units == UnitSystem.metric
            ? weightKg
            : UnitConversions.poundsFromKg(weightKg),
      );
    }
  }

  ParsedValue parseHeight(UnitSystem units) {
    return ProfileValidators.height(
      units: units,
      primary: units == UnitSystem.metric ? height.text : feet.text,
      inches: inches.text,
    );
  }

  ParsedValue parseWeight(UnitSystem units) {
    return ProfileValidators.weight(units: units, value: weight.text);
  }
}

class BodyFields extends StatelessWidget {
  const BodyFields({required this.units, required this.controllers, super.key});

  final UnitSystem units;
  final BodyFormControllers controllers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const keyboard = TextInputType.numberWithOptions(decimal: true);
    final isMetric = units == UnitSystem.metric;

    return Column(
      children: [
        if (isMetric)
          TextFormField(
            key: const Key('height_cm_field'),
            controller: controllers.height,
            keyboardType: keyboard,
            decoration: InputDecoration(labelText: l10n.heightCm),
            validator: (_) =>
                heightErrorText(l10n, controllers.parseHeight(units).error),
          )
        else
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: const Key('height_feet_field'),
                  controller: controllers.feet,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.heightFeet),
                  validator: (_) => heightErrorText(
                    l10n,
                    controllers.parseHeight(units).error,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  key: const Key('height_inches_field'),
                  controller: controllers.inches,
                  keyboardType: keyboard,
                  decoration: InputDecoration(labelText: l10n.heightInches),
                ),
              ),
            ],
          ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('weight_field'),
          controller: controllers.weight,
          keyboardType: keyboard,
          decoration: InputDecoration(
            labelText: isMetric ? l10n.weightKg : l10n.weightLb,
          ),
          validator: (_) =>
              weightErrorText(l10n, controllers.parseWeight(units).error),
        ),
      ],
    );
  }
}
