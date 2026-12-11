import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/equipment_eligibility.dart';
import 'package:workout_app/domain/owned_equipment.dart';

const _lb5 = 2.27, _lb25 = 11.34, _lb30 = 13.61, _lb35 = 15.88, _lb60 = 27.22;
const _farmer = "Farmer's Carry", _suitcase = 'Suitcase Carry';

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

  /// Which carries these dumbbells (kg -> count) allow.
  (bool farmer, bool suitcase) carries(Map<double, int> kg) {
    final available = OwnedEquipment(dumbbellsKg: kg).eligibilityCounts;
    return (
      canDo(byName[_farmer]!, available),
      canDo(byName[_suitcase]!, available),
    );
  }

  test('farmer carry needs a pair of 30s', () {
    expect(carries({_lb30: 2}), (true, false));
    expect(carries({_lb25: 2}), (false, false));
    expect(carries({_lb30: 1}), (false, false));
  });

  test('suitcase carry needs one 60', () {
    expect(carries({_lb60: 1}), (false, true));
    expect(carries({_lb35: 1}), (false, false));
  });

  test('one 35 and a light pair: neither, but pair moves still work', () {
    expect(carries({_lb35: 1, _lb5: 2}), (false, false));
    expect(
      OwnedEquipment(
        dumbbellsKg: {_lb35: 1, _lb5: 2},
      ).eligibilityCounts['Dumbbells'],
      2,
    );
  });

  test('weights not entered: go by the count', () {
    const pair = OwnedEquipment(counts: {'Dumbbells': 2});
    const single = OwnedEquipment(counts: {'Dumbbells': 1});
    expect(canDo(byName[_farmer]!, pair.eligibilityCounts), isTrue);
    expect(canDo(byName[_farmer]!, single.eligibilityCounts), isFalse);
    expect(canDo(byName[_suitcase]!, single.eligibilityCounts), isTrue);
  });
}
