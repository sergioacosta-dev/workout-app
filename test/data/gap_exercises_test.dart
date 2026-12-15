import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/movement_pattern.dart';
import 'package:workout_app/domain/stat_mapping.dart';

/// name -> (equipment, how many, role)
const _added = {
  'Dumbbell Hammer Curl': ('dumbbells', 2, 'strength'),
  'Dumbbell Reverse Fly': ('dumbbells', 2, 'strength'),
  'Dumbbell Shrug': ('dumbbells', 2, 'strength'),
  'Dumbbell Floor Fly': ('dumbbells', 2, 'strength'),
  'Dumbbell Triceps Kickback': ('dumbbells', 1, 'strength'),
  'Dumbbell Thruster': ('dumbbells', 2, 'strength'),
  'Dumbbell Calf Raise': ('dumbbells', 2, 'strength'),
  'Dumbbell Sumo Deadlift': ('dumbbells', 1, 'strength'),
  "Farmer's Carry": ('dumbbells', 2, 'strength'),
  'Dumbbell Pullover': ('dumbbells', 1, 'strength'),
  'Dumbbell Wrist Curl': ('dumbbells', 1, 'strength'),
  'Single-Leg Calf Raise': ('none', 1, 'strength'),
  'Side-Lying Inner Thigh Raise': ('none', 1, 'strength'),
  'Side-Lying Leg Raise': ('none', 1, 'strength'),
  // Lower-back work counts toward Core, so it lives in the core role.
  'Back Extension': ('none', 1, 'core'),
  'Wall Angel': ('none', 1, 'strength'),
  'Wrist Flexor Stretch': ('none', 1, 'mobility'),
  'Wrist Extensor Stretch': ('none', 1, 'mobility'),
  'Cross-Body Shoulder Stretch': ('none', 1, 'mobility'),
  'Overhead Triceps Stretch': ('none', 1, 'mobility'),
  'Doorway Chest Stretch': ('doorframe', 1, 'mobility'),
  'Wall Biceps Stretch': ('none', 1, 'mobility'),
  'Side-Reach Lat Stretch': ('none', 1, 'mobility'),
  'Knees-to-Chest Stretch': ('none', 1, 'mobility'),
  'Wall Ankle Stretch': ('none', 1, 'mobility'),
  'Side Lunge Inner Thigh Stretch': ('none', 1, 'mobility'),
  'Side-Lying Quad Stretch': ('none', 1, 'mobility'),
  'Standing Forward Fold': ('none', 1, 'mobility'),
  'Kneeling Hamstring Stretch': ('none', 1, 'mobility'),
  'Shoulder Rolls': ('none', 1, 'warmup'),
  'Torso Rotations': ('none', 1, 'warmup'),
  'Ankle Circles': ('none', 1, 'warmup'),
  'Wrist Circles': ('none', 1, 'warmup'),
  'Walking Knee Hugs': ('none', 1, 'warmup'),
  'Scapular Push-Up': ('none', 1, 'warmup'),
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

  test('the 35 gap exercises are seeded as agreed', () {
    expect(_added, hasLength(35));
    for (final entry in _added.entries) {
      final e = byName[entry.key];
      expect(e, isNotNull, reason: entry.key);
      expect(
        (e!.equipment, e.requiredQty, e.role),
        entry.value,
        reason: entry.key,
      );
      // Stretches and the carry are timed.
      expect(
        e.isHold,
        e.role == 'mobility' || entry.key == "Farmer's Carry",
        reason: entry.key,
      );
    }
    expect(byName, hasLength(251));
  });

  test('two-sided ritual moves say which side each set is', () {
    for (final n in ['Bow Stance', 'Crane Stance', 'Front Kick', 'Side Kick']) {
      expect(byName[n]?.instructions, contains('Left side on odd sets'),
          reason: n);
    }
  });

  test('the gaps now have tagged exercises', () {
    Iterable<ExercisesTableData> tagged(String muscle) =>
        byName.values.where((e) => e.muscleGroups.split(',').contains(muscle));
    for (final muscle in ['forearms', 'adductors', 'wrists', 'ankles']) {
      expect(tagged(muscle), isNotEmpty, reason: muscle);
    }
    for (final muscle in ['biceps', 'triceps', 'forearms']) {
      expect(
        tagged(muscle).where((e) => e.role == 'mobility'),
        isNotEmpty,
        reason: '$muscle stretch',
      );
    }
  });

  test('grip counts toward Pull and inner thighs toward Legs', () {
    expect(statWeights(byName['Dumbbell Wrist Curl']!), {StatKind.pull: 1.0});
    expect(statWeights(byName['Side-Lying Inner Thigh Raise']!), {
      StatKind.legs: 1.0,
    });
    expect(patternOf(byName['Dumbbell Wrist Curl']!), MovementPattern.pull);
    expect(
      patternOf(byName['Side-Lying Inner Thigh Raise']!),
      MovementPattern.legs,
    );
  });
}
