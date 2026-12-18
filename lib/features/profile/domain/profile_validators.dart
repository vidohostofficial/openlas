import 'package:openlas/features/profile/domain/unit_system.dart';

enum ProfileFieldError { notANumber, outOfRange }

/// [value] is metric (cm or kg). Both null = field left empty (it is optional).
typedef ParsedValue = ({double? value, ProfileFieldError? error});

/// Ranges match the database CHECK constraints (see supabase/migrations).
abstract final class ProfileValidators {
  static const double minHeightCm = 50;
  static const double maxHeightCm = 250;
  static const double minWeightKg = 20;
  static const double maxWeightKg = 300;

  static bool _isBlank(String? text) => (text ?? '').trim().isEmpty;

  static double? _parse(String? text) {
    final cleaned = (text ?? '').trim().replaceAll(',', '.');
    final parsed = double.tryParse(cleaned);
    if (parsed == null || !parsed.isFinite) return null;
    return parsed;
  }

  /// Metric: [primary] = cm. Imperial: [primary] = feet, [inches] = inches.
  static ParsedValue height({
    required UnitSystem units,
    String? primary,
    String? inches,
  }) {
    final double cm;
    if (units == UnitSystem.metric) {
      if (_isBlank(primary)) return (value: null, error: null);
      final parsed = _parse(primary);
      if (parsed == null) {
        return (value: null, error: ProfileFieldError.notANumber);
      }
      cm = parsed;
    } else {
      if (_isBlank(primary) && _isBlank(inches)) {
        return (value: null, error: null);
      }
      final feet = _isBlank(primary) ? 0.0 : _parse(primary);
      final inch = _isBlank(inches) ? 0.0 : _parse(inches);
      if (feet == null || inch == null) {
        return (value: null, error: ProfileFieldError.notANumber);
      }
      cm = UnitConversions.cmFromFeetInches(feet, inch);
    }
    final rounded = UnitConversions.roundToOneDecimal(cm);
    if (rounded < minHeightCm || rounded > maxHeightCm) {
      return (value: null, error: ProfileFieldError.outOfRange);
    }
    return (value: rounded, error: null);
  }

  /// Metric: [value] = kg. Imperial: [value] = pounds.
  static ParsedValue weight({required UnitSystem units, String? value}) {
    if (_isBlank(value)) return (value: null, error: null);
    final parsed = _parse(value);
    if (parsed == null) {
      return (value: null, error: ProfileFieldError.notANumber);
    }
    final kg = units == UnitSystem.metric
        ? parsed
        : UnitConversions.kgFromPounds(parsed);
    final rounded = UnitConversions.roundToOneDecimal(kg);
    if (rounded < minWeightKg || rounded > maxWeightKg) {
      return (value: null, error: ProfileFieldError.outOfRange);
    }
    return (value: rounded, error: null);
  }
}
