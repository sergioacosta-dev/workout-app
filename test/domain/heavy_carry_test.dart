import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/equipment_eligibility.dart';
import 'package:workout_app/domain/owned_equipment.dart';

const _lb5 = 2.27, _lb20 = 9.07, _lb35 = 15.88;

void main() {
  late AppDatabase db;
  late Map<String, ExercisesTableData> byName;

  setUpAll(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    byName = {
      for (final e in await db.exerciseDao.getAllExercises()) e.name: e,
    };
  });
  tearDownAll(() => db.close());

  bool can(String name, OwnedEquipment owned) =>
      canDo(byName[name]!, owned.eligibilityCounts);

  OwnedEquipment weights(Map<double, int> kg) =>
      OwnedEquipment(dumbbellsKg: kg);

  test('one heavy and a light pair: suitcase carry, not farmer carry', () {
    final owned = weights({_lb35: 1, _lb5: 2});
    expect(can("Farmer's Carry", owned), isFalse);
    expect(can('Suitcase Carry', owned), isTrue);
    // Other pair moves still work with the light pair.
    expect(owned.eligibilityCounts['Dumbbells'], 2);
  });

  test('a 20 lb pair is enough', () {
    expect(can("Farmer's Carry", weights({_lb20: 2})), isTrue);
  });

  test('only light dumbbells: neither carry', () {
    final owned = weights({_lb5: 2});
    expect(can("Farmer's Carry", owned), isFalse);
    expect(can('Suitcase Carry', owned), isFalse);
  });

  test('weights not entered: go by the count', () {
    const pair = OwnedEquipment(counts: {'Dumbbells': 2});
    const single = OwnedEquipment(counts: {'Dumbbells': 1});
    expect(can("Farmer's Carry", pair), isTrue);
    expect(can("Farmer's Carry", single), isFalse);
    expect(can('Suitcase Carry', single), isTrue);
  });
}
