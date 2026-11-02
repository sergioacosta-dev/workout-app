import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/equipment_eligibility.dart';

void main() {
  test('bodyweight exercises are always eligible', () {
    expect(isEligible(exerciseEquipment: 'none', requiredQty: 1, available: {}), isTrue);
  });

  test('exercise is eligible when available quantity meets requirement', () {
    expect(isEligible(exerciseEquipment: 'dumbbells', requiredQty: 2, available: {'dumbbells': 2}), isTrue);
  });

  test('exercise is ineligible when available quantity is below requirement', () {
    expect(isEligible(exerciseEquipment: 'dumbbells', requiredQty: 2, available: {'dumbbells': 1}), isFalse);
  });

  test('exercise is ineligible when the equipment is not available at all', () {
    expect(isEligible(exerciseEquipment: 'barbell', requiredQty: 1, available: {'dumbbells': 2}), isFalse);
  });

  test('equipment name matching is case-insensitive', () {
    expect(isEligible(exerciseEquipment: 'Dumbbells', requiredQty: 1, available: {'dumbbells': 1}), isTrue);
  });
}
