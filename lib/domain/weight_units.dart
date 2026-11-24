/// Display unit for weights. Stored and logged weights are always kilograms;
/// this only changes what the user sees and types.
enum WeightUnit { lb, kg }

const double kKgPerLb = 0.45359237;

/// Heaviest weight accepted anywhere (owned dumbbells and logged sets).
const double kMaxWeightKg = 250;

double toKg(double value, WeightUnit unit) =>
    unit == WeightUnit.lb ? value * kKgPerLb : value;

double fromKg(double kg, WeightUnit unit) =>
    unit == WeightUnit.lb ? kg / kKgPerLb : kg;

/// Map key for an owned weight: kilograms rounded to two decimals, so a
/// weight survives encode/decode and unit switches without float drift.
double weightKey(double kg) => (kg * 100).round() / 100;

/// "25 lb" / "11.5 kg": nearest 0.5, no trailing ".0".
String formatWeight(double kg, WeightUnit unit) {
  final v = (fromKg(kg, unit) * 2).round() / 2;
  final text = v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  return '$text ${unit.name}';
}
