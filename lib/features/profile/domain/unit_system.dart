/// Display units. Data is ALWAYS stored metric (cm, kg).
enum UnitSystem {
  metric('metric'),
  imperial('imperial');

  const UnitSystem(this.dbValue);

  final String dbValue;

  static UnitSystem fromDb(String? value) {
    return value == 'imperial' ? UnitSystem.imperial : UnitSystem.metric;
  }
}

abstract final class UnitConversions {
  static const double cmPerInch = 2.54;
  static const double kgPerPound = 0.45359237;

  static double cmFromFeetInches(double feet, double inches) {
    return (feet * 12 + inches) * cmPerInch;
  }

  static ({int feet, int inches}) feetInchesFromCm(double cm) {
    final totalInches = (cm / cmPerInch).round();
    return (feet: totalInches ~/ 12, inches: totalInches % 12);
  }

  static double kgFromPounds(double pounds) => pounds * kgPerPound;

  static double poundsFromKg(double kg) => kg / kgPerPound;

  static double roundToOneDecimal(double value) {
    return (value * 10).round() / 10;
  }
}
