import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/movement_pattern.dart';
import 'package:workout_app/domain/profile_questions.dart';
import 'package:workout_app/domain/session_formula.dart';
import 'package:workout_app/domain/session_generator.dart';

const _upper = {MovementPattern.push, MovementPattern.pull};
const _lower = {MovementPattern.legs};

void main() {
  late AppDatabase db;
  late List<ExercisesTableData> pool;

  setUpAll(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    pool = await db.exerciseDao.getAllExercises();
  });
  tearDownAll(() => db.close());

  SessionFill fill(WorkoutType type, int seed, {String time = '45 min'}) =>
      fillFormula(
        pool: pool,
        formula: defaultFormula(goal: 'Build muscle', time: time, type: type),
        availableEquipment: const {},
        level: FitnessLevel.beginner,
        type: type,
        random: Random(seed),
      );

  for (final (type, allowed) in [
    (WorkoutType.upperBody, _upper),
    (WorkoutType.lowerBody, _lower),
  ]) {
    test('${type.label}: every strength move trains that half', () {
      for (var seed = 0; seed < 20; seed++) {
        final strength = fill(type, seed)
            .exercises
            .where((g) => g.role == SessionRole.strength)
            .toList();
        expect(strength.length, greaterThanOrEqualTo(5));
        for (final g in strength) {
          expect(allowed, contains(patternOf(g.exercise)),
              reason: g.exercise.name);
        }
      }
    });

    test('${type.label}: swap stays in that half', () {
      for (var seed = 0; seed < 40; seed++) {
        final swap = pickReplacement(
          pool: pool,
          excludeExerciseIds: const {},
          availableEquipment: const {},
          role: SessionRole.strength,
          level: FitnessLevel.beginner,
          type: type,
          random: Random(seed),
        )!;
        expect(allowed, contains(patternOf(swap.exercise)),
            reason: swap.exercise.name);
      }
    });
  }

  test('Push and Pull presets keep to their own pattern', () {
    for (final (name, pattern) in [
      ('Push', MovementPattern.push),
      ('Pull', MovementPattern.pull),
    ]) {
      for (var seed = 0; seed < 20; seed++) {
        final strength = fillFormula(
          pool: pool,
          formula: const SessionFormula(
              [FormulaBlock(SessionRole.strength, 3)]),
          availableEquipment: const {'Dumbbells': 2},
          level: FitnessLevel.beginner,
          type: WorkoutType.upperBody,
          targets: upperPresets[name]!,
          random: Random(seed),
        ).exercises;
        expect(strength, isNotEmpty);
        expect({for (final g in strength) patternOf(g.exercise)}, {pattern});
      }
    }
  });

  test('only the types with a choice of muscles offer targets', () {
    expect(
      [for (final t in WorkoutType.values) if (targetsFor(t).isNotEmpty) t],
      [
        WorkoutType.strength,
        WorkoutType.fullBody,
        WorkoutType.upperBody,
        WorkoutType.lowerBody,
        WorkoutType.recovery,
      ],
    );
    expect(targetsName(upperPresets['Push']!), 'Push');
    expect(targetsName({MuscleTarget.chest, MuscleTarget.back}), 'Chest + Back');
  });

  test('every offered target has a move with a full set of gear', () {
    const gear = {'Dumbbells': 2, 'Pull-up Bar': 1, 'Bench': 1};
    for (final type in WorkoutType.values) {
      expect(
        availableTargets(pool, gear, FitnessLevel.beginner, type),
        targetsFor(type).toSet(),
        reason: type.label,
      );
    }
  });

  test('targets limit strength moves, for fill and swap', () {
    const targets = {MuscleTarget.back, MuscleTarget.biceps};
    const gear = {'Dumbbells': 2, 'Pull-up Bar': 1};
    const muscles = {'back', 'lats', 'biceps'};
    String primary(GeneratedExercise g) =>
        g.exercise.muscleGroups.split(',').first;
    for (var seed = 0; seed < 20; seed++) {
      final strength = fillFormula(
        pool: pool,
        formula: const SessionFormula(
            [FormulaBlock(SessionRole.strength, 6)]),
        availableEquipment: gear,
        level: FitnessLevel.beginner,
        type: WorkoutType.upperBody,
        targets: targets,
        random: Random(seed),
      ).exercises;
      expect(strength.length, 6);
      expect(strength.map(primary), everyElement(isIn(muscles)));
      final swap = pickReplacement(
        pool: pool,
        excludeExerciseIds: const {},
        availableEquipment: gear,
        role: SessionRole.strength,
        level: FitnessLevel.beginner,
        type: WorkoutType.upperBody,
        targets: targets,
        random: Random(seed),
      )!;
      expect(muscles, contains(primary(swap)));
    }
  });

  test('only targets the gear and level can train are offered', () {
    final bare = availableTargets(
        pool, const {}, FitnessLevel.beginner, WorkoutType.upperBody);
    expect(bare, {MuscleTarget.chest, MuscleTarget.back});
  });

  test('upper body mixes pushing and pulling', () {
    for (var seed = 0; seed < 20; seed++) {
      final patterns = fill(WorkoutType.upperBody, seed)
          .exercises
          .where((g) => g.role == SessionRole.strength)
          .map((g) => patternOf(g.exercise))
          .toSet();
      expect(patterns, _upper);
    }
  });

  test('the type shapes the blocks, whatever the goal', () {
    int count(WorkoutType type, SessionRole role) => defaultFormula(
          goal: 'Improve flexibility',
          time: '30 min',
          type: type,
        ).blocks.where((b) => b.role == role).fold(0, (s, b) => s + b.count);

    expect(count(WorkoutType.upperBody, SessionRole.strength), greaterThan(3));
    expect(count(WorkoutType.lowerBody, SessionRole.strength), greaterThan(3));
    expect(count(WorkoutType.core, SessionRole.core), greaterThan(3));
    expect(count(WorkoutType.cardio, SessionRole.cardio), greaterThan(3));
    expect(count(WorkoutType.stretch, SessionRole.mobility), greaterThan(3));
    expect(count(WorkoutType.stretch, SessionRole.strength), 0);
  });

  test('Strength is a warm-up and then only strength', () {
    final roles = {
      for (final b in defaultFormula(
        goal: 'Improve flexibility',
        time: '45 min',
        type: WorkoutType.strength,
      ).blocks)
        if (b.count > 0) b.role,
    };
    expect(roles, {SessionRole.warmup, SessionRole.strength});
    expect(WorkoutType.stretch.label, 'Flexibility');
  });

  test('the profile style picks the starting type', () {
    expect({
      for (final s in ProfileQuestion.style.options) s: typeForStyle(s),
    }, {
      'Weightlifting': WorkoutType.strength,
      'Cardio': WorkoutType.cardio,
      'HIIT': WorkoutType.cardio,
      'Yoga': WorkoutType.stretch,
      'Stretching': WorkoutType.stretch,
      'Mixed': WorkoutType.forYou,
    });
    expect(typeForStyle('mixed'), WorkoutType.forYou);
  });

  test('For you is the goal-based suggestion', () {
    String shape(SessionFormula f) =>
        [for (final b in f.blocks) '${b.role.name}:${b.count}'].join(',');
    expect(
      shape(defaultFormula(
          goal: 'Lose weight', time: '30 min', type: WorkoutType.forYou)),
      shape(defaultFormula(goal: 'Lose weight', time: '30 min')),
    );
  });

  test('every type fills completely for a beginner with no equipment', () {
    for (final type in WorkoutType.values) {
      for (final time in ['15 min', '30 min', '45 min', '60 min+']) {
        expect(fill(type, 1, time: time).unfilled, isEmpty,
            reason: '${type.label} $time');
      }
    }
  });

  group('recovery', () {
    const spots = [
      MuscleTarget.neckShoulders,
      MuscleTarget.chest,
      MuscleTarget.back,
      MuscleTarget.lowerBack,
      MuscleTarget.hips,
      MuscleTarget.glutes,
      MuscleTarget.hamstrings,
      MuscleTarget.quads,
      MuscleTarget.calves,
    ];
    const effortful = {
      'Warrior I',
      'Warrior II',
      'Tree Pose',
      'Seated Breathing',
      'Seated Stillness',
    };

    SessionFill recover(
      int seed, {
      String time = '30 min',
      Set<MuscleTarget> targets = const {},
      Map<String, int> gear = const {},
      FitnessLevel level = FitnessLevel.beginner,
    }) => fillFormula(
      pool: pool,
      formula: defaultFormula(
          goal: 'Build muscle', time: time, type: WorkoutType.recovery),
      availableEquipment: gear,
      level: level,
      type: WorkoutType.recovery,
      targets: targets,
      random: Random(seed),
    );

    bool inSpot(ExercisesTableData e, MuscleTarget t) =>
        e.muscleGroups.split(',').any((m) => t.muscles.contains(m.trim()));
    Set<MuscleTarget> covered(SessionFill f) => {
      for (final t in spots)
        if (f.exercises.any((g) => inSpot(g.exercise, t))) t,
    };

    test('offers the nine spots, all available with no equipment', () {
      expect(targetsFor(WorkoutType.recovery), spots);
      expect(
        availableTargets(
            pool, const {}, FitnessLevel.beginner, WorkoutType.recovery),
        spots.toSet(),
      );
    });

    test('is all stretches with no warm-up', () {
      const counts = {'15 min': 4, '30 min': 7, '45 min': 10, '60 min+': 13};
      for (final e in counts.entries) {
        final f = defaultFormula(
            goal: 'Build muscle', time: e.key, type: WorkoutType.recovery);
        expect([for (final b in f.blocks) (b.role, b.count)],
            [(SessionRole.mobility, e.value)]);
      }
    });

    test('two rounds of each hold', () {
      for (final (level, seconds) in [
        (FitnessLevel.beginner, 45),
        (FitnessLevel.advanced, 60),
      ]) {
        for (final g in recover(1, level: level).exercises) {
          expect((g.sets, g.reps, g.durationSec, g.restSec),
              (2, null, seconds, 15));
        }
      }
    });

    test('picked spots only, all of them, no repeats', () {
      const picked = {MuscleTarget.hamstrings, MuscleTarget.hips};
      for (var seed = 0; seed < 20; seed++) {
        final f = recover(seed, targets: picked);
        for (final g in f.exercises) {
          expect(picked.any((t) => inSpot(g.exercise, t)), isTrue,
              reason: g.exercise.name);
        }
        expect(covered(f), containsAll(picked));
        expect({for (final g in f.exercises) g.exercise.id},
            hasLength(f.exercises.length));
      }
    });

    test('nothing picked spreads around the body', () {
      final shortSpots = <MuscleTarget>{};
      for (var seed = 0; seed < 20; seed++) {
        expect(covered(recover(seed)).length, greaterThanOrEqualTo(7));
        expect(covered(recover(seed, time: '60 min+')), spots.toSet());
        shortSpots.addAll(covered(recover(seed, time: '15 min')));
      }
      // Which four spots a short session gets has to vary.
      expect(shortSpots, spots.toSet());
    });

    test('never effortful poses, even with a mat', () {
      for (var seed = 0; seed < 20; seed++) {
        final f = recover(seed, time: '60 min+', gear: {'yoga mat': 1});
        expect({for (final g in f.exercises) g.exercise.name}
            .intersection(effortful), isEmpty);
      }
    });

    test('a narrow pick comes up short instead of repeating', () {
      final f = recover(1, time: '60 min+', targets: {MuscleTarget.quads});
      expect(f.exercises, hasLength(2));
      expect(f.unfilled, hasLength(11));
    });

    test('a swap stays in the picked spots with two rounds', () {
      for (var seed = 0; seed < 20; seed++) {
        final g = pickReplacement(
          pool: pool,
          excludeExerciseIds: const {},
          availableEquipment: const {},
          role: SessionRole.mobility,
          level: FitnessLevel.beginner,
          type: WorkoutType.recovery,
          targets: {MuscleTarget.hips},
          random: Random(seed),
        )!;
        expect(inSpot(g.exercise, MuscleTarget.hips), isTrue);
        expect(g.sets, 2);
      }
    });
  });
}
