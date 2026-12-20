import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/equipment_eligibility.dart';
import 'package:workout_app/domain/equipment_needs.dart';
import 'package:workout_app/domain/movement_pattern.dart';
import 'package:workout_app/domain/session_formula.dart';
import 'package:workout_app/domain/session_generator.dart';

const _roles = {'warmup', 'cardio', 'strength', 'core', 'mobility'};
const _tiers = ['beginner', 'intermediate', 'advanced'];
const _styles = {'weightlifting', 'cardio', 'hiit', 'yoga', 'stretching'};
const _presetEquipment = [
  'dumbbells',
  'barbell',
  'bench',
  'kettlebell',
  'resistance bands',
  'pull-up bar',
  'yoga mat',
  'medicine ball',
  'jump rope',
  'chair',
  'sturdy table',
  'doorframe',
];
// Furniture presets with a single dedicated exercise (rows) so far.
const _singleUseEquipment = {'sturdy table', 'doorframe'};

void main() {
  late AppDatabase db;
  late List<ExercisesTableData> all;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    all = await db.exerciseDao.getAllExercises();
  });
  tearDown(() => db.close());

  List<ExercisesTableData> eligible(Map<String, int> equipment, String role) =>
      all
          .where(
            (e) =>
                e.role == role &&
                e.tier == 'beginner' &&
                isEligible(
                  exerciseEquipment: e.equipment,
                  requiredQty: e.requiredQty,
                  available: equipment,
                ),
          )
          .toList();

  void expectCoverage(Map<String, int> equipment) {
    const minimums = {
      'warmup': 3,
      'cardio': 5,
      'strength': 5,
      'core': 4,
      'mobility': 4,
    };
    minimums.forEach((role, min) {
      expect(
        eligible(equipment, role).length,
        greaterThanOrEqualTo(min),
        reason: '$role with $equipment',
      );
    });
  }

  test(
    'library has at least 80 exercises',
    () => expect(all.length, greaterThanOrEqualTo(80)),
  );

  test(
    'no-equipment beginner core pool has at least 6 exercises',
    () => expect(eligible({}, 'core').length, greaterThanOrEqualTo(6)),
  );

  test('library has at least 6 one-sided (single dumbbell) exercises', () {
    final singles = all.where(
      (e) => e.equipment == 'dumbbells' && e.requiredQty == 1,
    );
    expect(singles.length, greaterThanOrEqualTo(6));
    for (final e in singles) {
      expect(e.instructions.trim(), isNotEmpty, reason: e.name);
      expect({'strength', 'core'}, contains(e.role), reason: e.name);
    }
    final patterns = {for (final e in singles) patternOf(e)};
    expect(patterns, containsAll([
      MovementPattern.push,
      MovementPattern.pull,
      MovementPattern.legs,
    ]));
  });

  test('names are unique', () {
    expect(all.map((e) => e.name).toSet().length, all.length);
  });

  test('every row has a valid role, tier and style', () {
    for (final e in all) {
      expect(_roles, contains(e.role), reason: e.name);
      expect(_tiers, contains(e.tier), reason: e.name);
      expect(_styles, contains(e.style), reason: e.name);
    }
  });

  test('every progressesTo names an existing preset', () {
    final names = all.map((e) => e.name).toSet();
    for (final e in all.where((e) => e.progressesTo != null)) {
      expect(names, contains(e.progressesTo), reason: e.name);
    }
  });

  test('progressesTo never loops', () {
    final byName = {for (final e in all) e.name: e};
    for (final start in all) {
      final seen = <String>{};
      for (String? n = start.name; n != null; n = byName[n]?.progressesTo) {
        expect(seen.add(n), isTrue, reason: '${start.name} loops at $n');
      }
    }
  });

  test('progressesTo never points to an easier tier', () {
    final byName = {for (final e in all) e.name: e};
    for (final e in all.where((e) => e.progressesTo != null)) {
      final next = byName[e.progressesTo]!;
      expect(
        _tiers.indexOf(next.tier),
        greaterThanOrEqualTo(_tiers.indexOf(e.tier)),
        reason: '${e.name} -> ${next.name}',
      );
    }
  });

  test('no-equipment beginner strength pool covers push, pull and legs', () {
    final pool = eligible({}, 'strength');
    for (final p in [
      MovementPattern.push,
      MovementPattern.pull,
      MovementPattern.legs,
    ]) {
      expect(
        pool.where((e) => patternOf(e) == p).length,
        greaterThanOrEqualTo(3),
        reason: '$p',
      );
    }
  });

  test('Tricep Dip needs a chair', () {
    final dip = all.firstWhere((e) => e.name == 'Tricep Dip');
    expect(dip.equipment.toLowerCase(), 'chair');
  });

  test('at least 8 progression chains exist, including the push-up chain', () {
    final byName = {for (final e in all) e.name: e};
    expect(
      all.where((e) => e.progressesTo != null).length,
      greaterThanOrEqualTo(8),
    );
    expect(byName['Push-Up']!.progressesTo, 'Diamond Push-Up');
    expect(byName['Diamond Push-Up']!.progressesTo, 'Archer Push-Up');
  });

  test('bodyweight beginner coverage', () => expectCoverage({}));

  test('yoga mat + jump rope beginner coverage', () {
    expectCoverage({'Yoga Mat': 1, 'Jump Rope': 1});
    expect(
      all.where((e) => e.equipment == 'jump rope').length,
      greaterThanOrEqualTo(3),
    );
    expect(
      all.where((e) => e.equipment == 'yoga mat').length,
      greaterThanOrEqualTo(4),
    );
  });

  test('each preset equipment item has at least 3 exercises', () {
    for (final name in _presetEquipment) {
      expect(
        all.where((e) => equipmentNeeds(e.equipment).contains(name)).length,
        greaterThanOrEqualTo(_singleUseEquipment.contains(name) ? 1 : 3),
        reason: name,
      );
    }
  });

  test('1 dumbbell still yields strength coverage', () {
    expect(
      eligible({'dumbbells': 1}, 'strength').length,
      greaterThanOrEqualTo(5),
    );
  });

  test('mat + rope at 30 min yields a full mixed session', () {
    final formula = defaultFormula(goal: 'Stay active', time: '30 min');
    for (var seed = 0; seed < 20; seed++) {
      final fill = fillFormula(
        pool: all,
        formula: formula,
        availableEquipment: {'Yoga Mat': 1, 'Jump Rope': 1},
        level: FitnessLevel.beginner,
        random: Random(seed),
      );
      expect(fill.unfilled, isEmpty, reason: 'seed $seed');
      expect(fill.exercises.length, 7);
      final equipment = fill.exercises.map((g) => g.exercise.equipment);
      expect(equipment, contains('jump rope'));
      expect(equipment, contains('yoga mat'));
    }
  });

  test('every level and session length fills completely with no equipment', () {
    for (final level in FitnessLevel.values) {
      for (final time in ['15 min', '30 min', '45 min', '60 min+']) {
        final fill = fillFormula(
          pool: all,
          formula: defaultFormula(goal: 'Build muscle', time: time),
          availableEquipment: const {},
          level: level,
          random: Random(3),
        );
        expect(fill.unfilled, isEmpty, reason: '$level $time');
      }
    }
  });

  test('jump rope progression runs bounce -> alternate foot, boxer -> double under', () {
    final byName = {for (final e in all) e.name: e};
    expect(byName['Boxer Skip']!.tier, 'beginner');
    expect(byName['Alternate Foot Skip']!.tier, 'intermediate');
    expect(byName['Basic Bounce']!.progressesTo, 'Alternate Foot Skip');
    expect(byName['Boxer Skip']!.progressesTo, 'Double Under');
  });

  test('every strength exercise has a movement pattern', () {
    final unmapped = all
        .where((e) =>
            e.role == 'strength' &&
            e.muscleGroups.split(',').first.trim().toLowerCase() !=
                'full body' &&
            patternOf(e) == MovementPattern.other)
        .map((e) => '${e.name} (${e.muscleGroups})');
    expect(unmapped, isEmpty);
  });
}
