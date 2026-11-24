import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/weight_units.dart';

void main() {
  test('owner dumbbells round-trip through kilograms in pounds', () {
    for (final lb in [10.0, 25.0, 35.0]) {
      final kg = weightKey(toKg(lb, WeightUnit.lb));
      expect(formatWeight(kg, WeightUnit.lb), '${lb.toInt()} lb');
    }
  });

  test('formatWeight rounds to the nearest half and drops a trailing .0', () {
    expect(formatWeight(11.3, WeightUnit.kg), '11.5 kg');
    expect(formatWeight(10, WeightUnit.kg), '10 kg');
  });

  test('fromKg inverts toKg', () {
    expect(fromKg(toKg(22.5, WeightUnit.kg), WeightUnit.kg), 22.5);
    expect(fromKg(toKg(45, WeightUnit.lb), WeightUnit.lb), closeTo(45, 1e-9));
  });

  test('weightKey rounds to two decimals', () {
    expect(weightKey(4.5359237), 4.54);
    expect(weightKey(11.339809), 11.34);
  });
}
