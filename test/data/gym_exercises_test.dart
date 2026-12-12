import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/coaching/coaching_library.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/equipment_catalog.dart';
import 'package:workout_app/domain/equipment_needs.dart';
import 'package:workout_app/domain/stat_mapping.dart';

/// name -> (equipment, how many, role)
const _samples = {
  'Barbell Bench Press': ('barbell+bench+squat rack', 1, 'strength'),
  'Incline Dumbbell Press': ('dumbbells+incline bench', 2, 'strength'),
  'Cable Triceps Pushdown': ('cable machine', 1, 'strength'),
  'Lat Pulldown': ('lat pulldown machine', 1, 'strength'),
  'Leg Press': ('leg press', 1, 'strength'),
  'Treadmill Walk or Jog': ('treadmill', 1, 'cardio'),
  'Suspension Row': ('suspension straps', 1, 'strength'),
  'Kneeling Ab Wheel Rollout': ('ab wheel', 1, 'core'),
  'Foam Roll Quads': ('foam roller', 1, 'mobility'),
  'Trap Bar Deadlift': ('trap bar', 1, 'strength'),
};

void main() {
  late AppDatabase db;
  late Map<String, ExercisesTableData> byName;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    byName = {
      for (final e in await db.exerciseDao.getAllExercises()) e.name: e,
    };
  });
  tearDown(() => db.close());

  test('the ten gym samples are seeded for beginners with coaching', () {
    for (final entry in _samples.entries) {
      final e = byName[entry.key];
      expect(e, isNotNull, reason: entry.key);
      expect((e!.equipment, e.requiredQty, e.role), entry.value,
          reason: entry.key);
      expect(e.tier, 'beginner', reason: entry.key);
      expect(e.isHold, e.role == 'mobility', reason: entry.key);
      expect(kCoaching, contains(entry.key));
    }
  });

  test('barbell and bench moves list everything they need', () {
    expect(byName['Barbell Squat']!.equipment, 'barbell+squat rack');
    expect(byName['Barbell Overhead Press']!.equipment, 'barbell+squat rack');
    expect(byName['Dumbbell Bench Press']!.equipment, 'dumbbells+bench');
  });

  test('every needed item is in the catalog', () {
    final catalog = {
      for (final (_, items) in kEquipmentGroups)
        for (final i in items) i.toLowerCase(),
    };
    for (final e in byName.values) {
      expect(catalog, containsAll(equipmentNeeds(e.equipment)),
          reason: e.name);
    }
  });

  test('every preset feeds at least one stat', () {
    final none = [
      for (final e in byName.values)
        if (statWeights(e).isEmpty &&
            !const {'Seated Breathing', 'Seated Stillness'}.contains(e.name))
          e.name,
    ];
    expect(none, isEmpty);
  });

  // Practice paces lift 1 s / hold / lower 3 s, or the reverse. A rep that
  // begins with the effort (press from the chest, any pull) starts by lifting.
  test('the samples practise in the order the rep really runs', () {
    const startsWithLift = {
      'Incline Dumbbell Press',
      'Cable Triceps Pushdown',
      'Lat Pulldown',
      'Suspension Row',
      'Trap Bar Deadlift',
    };
    for (final name in _samples.keys) {
      final c = kCoaching[name]!;
      expect(c.startsWithLift, startsWithLift.contains(name), reason: name);
      expect(c.oneSided, isFalse, reason: name);
      expect(
        c.timerOnly,
        name == 'Treadmill Walk or Jog' || name == 'Foam Roll Quads',
        reason: name,
      );
    }
  });
}
