import 'package:flutter_test/flutter_test.dart';
import 'package:openlas/features/profile/domain/goal_type.dart';
import 'package:openlas/features/profile/domain/profile_validators.dart';
import 'package:openlas/features/profile/domain/unit_system.dart';

void main() {
  group('height', () {
    test('empty is allowed (optional)', () {
      final result = ProfileValidators.height(
        units: UnitSystem.metric,
        primary: '  ',
      );
      expect(result.value, isNull);
      expect(result.error, isNull);
    });

    test('metric accepts cm and comma decimals', () {
      expect(
        ProfileValidators.height(units: UnitSystem.metric, primary: '172').value,
        172,
      );
      expect(
        ProfileValidators.height(
          units: UnitSystem.metric,
          primary: '172,5',
        ).value,
        172.5,
      );
    });

    test('rejects text and out-of-range values', () {
      expect(
        ProfileValidators.height(units: UnitSystem.metric, primary: 'abc').error,
        ProfileFieldError.notANumber,
      );
      expect(
        ProfileValidators.height(units: UnitSystem.metric, primary: '49').error,
        ProfileFieldError.outOfRange,
      );
      expect(
        ProfileValidators.height(units: UnitSystem.metric, primary: '251').error,
        ProfileFieldError.outOfRange,
      );
      expect(
        ProfileValidators.height(units: UnitSystem.metric, primary: '50').error,
        isNull,
      );
      expect(
        ProfileValidators.height(units: UnitSystem.metric, primary: '250').error,
        isNull,
      );
    });

    test('imperial converts feet and inches to cm', () {
      final result = ProfileValidators.height(
        units: UnitSystem.imperial,
        primary: '5',
        inches: '10',
      );
      expect(result.value, 177.8);
      expect(result.error, isNull);
    });

    test('imperial with only feet works; both empty is allowed', () {
      expect(
        ProfileValidators.height(
          units: UnitSystem.imperial,
          primary: '6',
        ).value,
        182.9,
      );
      final empty = ProfileValidators.height(
        units: UnitSystem.imperial,
        primary: '',
        inches: '',
      );
      expect(empty.value, isNull);
      expect(empty.error, isNull);
    });
  });

  group('weight', () {
    test('metric kg and range limits', () {
      expect(
        ProfileValidators.weight(units: UnitSystem.metric, value: '68.5').value,
        68.5,
      );
      expect(
        ProfileValidators.weight(units: UnitSystem.metric, value: '19').error,
        ProfileFieldError.outOfRange,
      );
      expect(
        ProfileValidators.weight(units: UnitSystem.metric, value: '301').error,
        ProfileFieldError.outOfRange,
      );
      expect(
        ProfileValidators.weight(units: UnitSystem.metric, value: 'x').error,
        ProfileFieldError.notANumber,
      );
    });

    test('imperial pounds convert to kg', () {
      expect(
        ProfileValidators.weight(units: UnitSystem.imperial, value: '150').value,
        68.0,
      );
    });
  });

  group('conversions and enums', () {
    test('feet and inches from cm', () {
      final converted = UnitConversions.feetInchesFromCm(177.8);
      expect(converted.feet, 5);
      expect(converted.inches, 10);
    });

    test('goal db values round-trip', () {
      for (final goal in GoalType.values) {
        expect(GoalType.fromDb(goal.dbValue), goal);
      }
      expect(GoalType.fromDb('bogus'), isNull);
      expect(GoalType.fromDb(null), isNull);
    });

    test('unit db values round-trip with metric as default', () {
      expect(UnitSystem.fromDb('imperial'), UnitSystem.imperial);
      expect(UnitSystem.fromDb('metric'), UnitSystem.metric);
      expect(UnitSystem.fromDb(null), UnitSystem.metric);
    });
  });
}
