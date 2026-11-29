import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/coaching/coaching_library.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/equipment_catalog.dart';
import 'package:workout_app/domain/equipment_eligibility.dart';
import 'package:workout_app/domain/equipment_needs.dart';
import 'package:workout_app/domain/owned_equipment.dart';
import 'package:workout_app/domain/session_formula.dart';
import 'package:workout_app/domain/session_generator.dart';

// Flags: L = the rep starts with the effort, S = one side at a time,
// T = timer only, H = timed hold. B/I/A = tier.
const _b = 'beginner', _i = 'intermediate', _a = 'advanced';
const _str = 'strength', _core = 'core', _car = 'cardio', _mob = 'mobility';

/// name -> (equipment, how many, role, tier, flags), decided from how each rep
/// really runs, before its coaching was written.
const _added = <String, (String, int, String, String, String)>{
  // Free weights, racks and benches
  'EZ Bar Curl': ('ez curl bar', 1, _str, _b, 'L'),
  'EZ Bar Lying Triceps Extension': ('ez curl bar+bench', 1, _str, _b, ''),
  'EZ Bar Preacher Curl': ('ez curl bar+preacher bench', 1, _str, _b, 'L'),
  'Dumbbell Preacher Curl': ('dumbbells+preacher bench', 1, _str, _b, 'LS'),
  'Incline Dumbbell Curl': ('dumbbells+incline bench', 2, _str, _b, 'L'),
  'Chest-Supported Dumbbell Row': ('dumbbells+incline bench', 2, _str, _b, 'L'),
  'Seated Dumbbell Shoulder Press': ('dumbbells+bench', 2, _str, _b, 'L'),
  'Dumbbell Hip Thrust': ('dumbbells+bench', 1, _str, _b, 'L'),
  'Kettlebell Goblet Squat': ('kettlebell', 1, _str, _b, ''),
  'Trap Bar Shrug': ('trap bar', 1, _str, _b, 'L'),
  'Barbell Curl': ('barbell', 1, _str, _b, 'L'),
  'Barbell Romanian Deadlift': ('barbell+squat rack', 1, _str, _b, ''),
  'Barbell Hip Thrust': ('barbell+bench', 1, _str, _i, 'L'),
  'Barbell Front Squat': ('barbell+squat rack', 1, _str, _i, ''),
  'Barbell Good Morning': ('barbell+squat rack', 1, _str, _i, ''),
  'Barbell Reverse Lunge': ('barbell+squat rack', 1, _str, _i, ''),
  'Close-Grip Bench Press': ('barbell+bench+squat rack', 1, _str, _i, ''),
  'Incline Barbell Press': (
    'barbell+incline bench+squat rack',
    1,
    _str,
    _i,
    '',
  ),
  'Barbell Hang Power Clean': ('barbell', 1, _str, _a, 'L'),
  'Dip Support Hold': ('dip station', 1, _str, _b, 'H'),
  'Dip Station Knee Raise': ('dip station', 1, _core, _b, 'L'),
  'Parallel Bar Dip': ('dip station', 1, _str, _i, ''),
  'Back Extension Bench Raise': ('back extension bench', 1, _core, _b, ''),
  // Cables
  'Seated Cable Row': ('cable machine', 1, _str, _b, 'L'),
  'Cable Chest Press': ('cable machine', 1, _str, _b, 'L'),
  'Cable Chest Fly': ('cable machine', 1, _str, _b, 'L'),
  'Cable Biceps Curl': ('cable machine', 1, _str, _b, 'L'),
  'Cable Face Pull': ('cable machine', 1, _str, _b, 'L'),
  'Cable Lateral Raise': ('cable machine', 1, _str, _b, 'LS'),
  'Cable Pull-Through': ('cable machine', 1, _str, _b, ''),
  'Cable Glute Kickback': ('cable machine', 1, _str, _b, 'LS'),
  'Cable Pallof Press': ('cable machine', 1, _core, _b, 'LS'),
  'Kneeling Cable Crunch': ('cable machine', 1, _core, _b, 'L'),
  'Cable Wood Chop': ('cable machine', 1, _core, _b, 'LS'),
  // Machines
  'Smith Machine Squat': ('smith machine', 1, _str, _b, ''),
  'Smith Machine Bench Press': ('smith machine+bench', 1, _str, _b, ''),
  'Smith Machine Shoulder Press': ('smith machine+bench', 1, _str, _i, 'L'),
  'Hack Squat': ('hack squat machine', 1, _str, _b, ''),
  'Leg Press Calf Raise': ('leg press', 1, _str, _b, 'L'),
  'Machine Leg Extension': ('leg extension machine', 1, _str, _b, 'L'),
  'Machine Leg Curl': ('leg curl machine', 1, _str, _b, 'L'),
  'Machine Hip Abduction': ('hip abductor machine', 1, _str, _b, 'L'),
  'Machine Hip Adduction': ('hip adductor machine', 1, _str, _b, 'L'),
  'Machine Calf Raise': ('calf raise machine', 1, _str, _b, 'L'),
  'Machine Seated Row': ('seated row machine', 1, _str, _b, 'L'),
  'Machine Chest Press': ('chest press machine', 1, _str, _b, 'L'),
  'Machine Shoulder Press': ('shoulder press machine', 1, _str, _b, 'L'),
  'Pec Deck Fly': ('pec deck', 1, _str, _b, 'L'),
  'Machine Assisted Pull-Up': ('assisted pull-up machine', 1, _str, _b, 'L'),
  // Cardio
  'Exercise Bike Ride': ('exercise bike', 1, _car, _b, 'T'),
  'Elliptical Stride': ('elliptical', 1, _car, _b, 'T'),
  'Rowing Machine Row': ('rowing machine', 1, _car, _b, 'T'),
  'Stair Climber Climb': ('stair climber', 1, _car, _b, 'T'),
  'Battle Rope Waves': ('battle ropes', 1, _car, _b, 'T'),
  'Battle Rope Slams': ('battle ropes', 1, _car, _b, 'T'),
  'Box Jump': ('plyo box', 1, _car, _i, 'T'),
  // Other gear
  'Plyo Box Step-Up': ('plyo box', 1, _str, _b, 'L'),
  'Box Squat': ('plyo box', 1, _str, _b, ''),
  'Suspension Squat': ('suspension straps', 1, _str, _b, ''),
  'Suspension Chest Press': ('suspension straps', 1, _str, _i, ''),
  'Suspension Biceps Curl': ('suspension straps', 1, _str, _b, 'L'),
  'Stability Ball Crunch': ('stability ball', 1, _core, _b, 'L'),
  'Stability Ball Leg Curl': ('stability ball', 1, _str, _i, 'L'),
  'Foam Roll Upper Back': ('foam roller', 1, _mob, _b, 'HT'),
  'Foam Roll Calves': ('foam roller', 1, _mob, _b, 'HT'),
  'Foam Roll Glutes': ('foam roller', 1, _mob, _b, 'HST'),
  'Table Incline Push-Up': ('sturdy table', 1, _str, _b, ''),
};

const _newMachines = [
  'smith machine',
  'leg press',
  'hack squat machine',
  'leg extension machine',
  'leg curl machine',
  'hip abductor machine',
  'hip adductor machine',
  'calf raise machine',
  'lat pulldown machine',
  'seated row machine',
  'chest press machine',
  'shoulder press machine',
  'pec deck',
  'assisted pull-up machine',
  ...kCardioMachines,
];

void main() {
  late AppDatabase db;
  late List<ExercisesTableData> all;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    all = await db.exerciseDao.getAllExercises();
  });
  tearDown(() => db.close());

  Map<String, int> everything() => {
    ...withFullGym(const OwnedEquipment()).counts,
    for (final n in kNotInFullGym) n: 1,
  };

  test('every catalog item has a beginner exercise', () {
    final available = everything();
    final uncovered = [
      for (final (_, items) in kEquipmentGroups)
        for (final item in items)
          if (!all.any(
            (e) =>
                e.tier == _b &&
                equipmentNeeds(e.equipment).contains(item.toLowerCase()) &&
                isEligible(
                  exerciseEquipment: e.equipment,
                  requiredQty: e.requiredQty,
                  available: available,
                ),
          ))
            item,
    ];
    expect(uncovered, isEmpty);
  });

  test('main items have at least 5 exercises, each machine at least 1', () {
    int count(String item) =>
        all.where((e) => equipmentNeeds(e.equipment).contains(item)).length;
    for (final item in ['barbell', 'cable machine', 'bench']) {
      expect(count(item), greaterThanOrEqualTo(5), reason: item);
    }
    for (final item in _newMachines) {
      expect(count(item), greaterThanOrEqualTo(1), reason: item);
    }
  });

  test('each added exercise is seeded with the agreed facts', () {
    final byName = {for (final e in all) e.name: e};
    for (final entry in _added.entries) {
      final e = byName[entry.key];
      expect(e, isNotNull, reason: entry.key);
      final (equipment, qty, role, tier, flags) = entry.value;
      expect(
        (e!.equipment, e.requiredQty, e.role, e.tier, e.isHold),
        (equipment, qty, role, tier, flags.contains('H')),
        reason: entry.key,
      );
      final c = kCoaching[entry.key];
      expect(c, isNotNull, reason: entry.key);
      expect(
        (c!.startsWithLift, c.oneSided, c.timerOnly),
        (flags.contains('L'), flags.contains('S'), flags.contains('T')),
        reason: entry.key,
      );
    }
  });

  test('cardio machines count as machines, ropes and box do not', () {
    final byName = {for (final e in all) e.name: e};
    for (final name in [
      'Treadmill Walk or Jog',
      'Exercise Bike Ride',
      'Elliptical Stride',
      'Rowing Machine Row',
      'Stair Climber Climb',
    ]) {
      expect(isCardioMachine(byName[name]!), isTrue, reason: name);
    }
    for (final name in ['Battle Rope Waves', 'Box Jump']) {
      expect(isCardioMachine(byName[name]!), isFalse, reason: name);
    }
  });

  test('a full gym fills every beginner workout with one machine at most', () {
    final available = everything();
    for (final goal in [
      'Build muscle',
      'Lose weight',
      'Improve endurance',
      'Stay active',
      'Reduce stress',
      'Improve flexibility',
    ]) {
      for (final time in ['15 min', '30 min', '45 min', '60 min+']) {
        for (var seed = 0; seed < 20; seed++) {
          final fill = fillFormula(
            pool: all,
            formula: defaultFormula(goal: goal, time: time),
            availableEquipment: available,
            level: FitnessLevel.beginner,
            random: Random(seed),
          );
          final why = '$goal $time seed $seed';
          expect(fill.unfilled, isEmpty, reason: why);
          expect(
            fill.exercises.where((g) => isCardioMachine(g.exercise)).length,
            lessThanOrEqualTo(1),
            reason: why,
          );
          for (final g in fill.exercises) {
            expect(g.exercise.tier, _b, reason: why);
            expect(
              isEligible(
                exerciseEquipment: g.exercise.equipment,
                requiredQty: g.exercise.requiredQty,
                available: available,
              ),
              isTrue,
              reason: why,
            );
          }
        }
      }
    }
  });

  // A beginner follows this with real weights: say how the bar gets into
  // position and how it gets put away.
  test('rack and lying moves say how to start and finish safely', () {
    String setup(String name) => kCoaching[name]!.setup.join(' ');
    String last(String name) => kCoaching[name]!.steps.last;
    for (final name in ['Barbell Squat', 'Barbell Romanian Deadlift']) {
      expect(setup(name), contains('hooks'), reason: name);
      expect(setup(name), contains('step back'), reason: name);
      expect(last(name), contains('After the last rep'), reason: name);
      expect(last(name), contains('hooks'), reason: name);
    }
    expect(setup('Barbell Romanian Deadlift'), isNot(contains('Pick the bar')));
    const lying = 'EZ Bar Lying Triceps Extension';
    expect(setup(lying), contains('lie back'));
    expect(last(lying), contains('After the last rep'));
    expect(last(lying), contains('sit up'));
  });
}
