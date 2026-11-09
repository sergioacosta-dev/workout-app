import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/movement_pattern.dart';
import 'package:workout_app/domain/session_formula.dart';
import 'package:workout_app/domain/session_generator.dart';

int _nextId = 0;

ExercisesTableData _ex(
  String name, {
  required String role,
  String muscles = 'chest',
  String equipment = 'none',
  String tier = 'beginner',
  int qty = 1,
  bool hold = false,
}) =>
    ExercisesTableData(
      id: ++_nextId,
      name: name,
      muscleGroups: muscles,
      equipment: equipment,
      style: 'weightlifting',
      instructions: '',
      isHold: hold,
      isPreset: true,
      requiredQty: qty,
      role: role,
      tier: tier,
      progressesTo: null,
    );

SessionFormula _f(Map<SessionRole, int> m) =>
    SessionFormula([for (final e in m.entries) FormulaBlock(e.key, e.value)]);

SessionFill _fill(
  List<ExercisesTableData> pool,
  SessionFormula f, {
  Map<String, int> equipment = const {},
  FitnessLevel level = FitnessLevel.beginner,
  int seed = 1,
}) =>
    fillFormula(
      pool: pool,
      formula: f,
      availableEquipment: equipment,
      level: level,
      random: Random(seed),
    );

void main() {
  test('only uses exercises whose role matches the block', () {
    final pool = [
      _ex('A', role: 'cardio'),
      _ex('B', role: 'strength'),
      _ex('C', role: 'core'),
    ];
    final fill = _fill(pool, _f({SessionRole.cardio: 1, SessionRole.core: 1}));
    expect(fill.exercises.map((g) => g.role), [SessionRole.cardio, SessionRole.core]);
    expect(fill.exercises.map((g) => g.exercise.role), ['cardio', 'core']);
  });

  test('no exercise appears twice', () {
    final pool = [for (var i = 0; i < 6; i++) _ex('S$i', role: 'strength', muscles: 'm$i')];
    final fill = _fill(pool, _f({SessionRole.strength: 6}));
    expect(fill.exercises.map((g) => g.exercise.id).toSet().length, 6);
  });

  test('beginner never gets advanced; advanced may get beginner', () {
    final pool = [
      _ex('Easy', role: 'strength', tier: 'beginner'),
      _ex('Hard', role: 'strength', tier: 'advanced', muscles: 'back'),
    ];
    final b = _fill(pool, _f({SessionRole.strength: 2}));
    expect(b.exercises.map((g) => g.exercise.name), ['Easy']);
    final a = _fill(pool, _f({SessionRole.strength: 2}), level: FitnessLevel.advanced);
    expect(a.exercises.length, 2);
  });

  test('equipment-specific exercises are preferred', () {
    final pool = [
      _ex('Plain', role: 'cardio'),
      _ex('Rope', role: 'cardio', equipment: 'jump rope'),
    ];
    for (var seed = 0; seed < 20; seed++) {
      final fill = _fill(pool, _f({SessionRole.cardio: 1}),
          equipment: {'jump rope': 1}, seed: seed);
      expect(fill.exercises.single.exercise.name, 'Rope');
    }
  });

  test('exercises needing unavailable equipment are excluded', () {
    final pool = [_ex('Rope', role: 'cardio', equipment: 'jump rope')];
    expect(_fill(pool, _f({SessionRole.cardio: 1})).exercises, isEmpty);
  });

  test('1 dumbbell: a requiredQty 2 exercise is excluded, bodyweight fills', () {
    final pool = [
      _ex('Press', role: 'strength', equipment: 'dumbbells', qty: 2),
      _ex('Push-Up', role: 'strength'),
    ];
    final fill = _fill(pool, _f({SessionRole.strength: 1}), equipment: {'Dumbbells': 1});
    expect(fill.exercises.single.exercise.name, 'Push-Up');
  });

  test('prefers an unused muscle group within a block', () {
    final pool = [
      _ex('Chest1', role: 'strength', muscles: 'chest'),
      _ex('Chest2', role: 'strength', muscles: 'chest'),
      _ex('Back1', role: 'strength', muscles: 'back'),
    ];
    for (var seed = 0; seed < 20; seed++) {
      final fill = _fill(pool, _f({SessionRole.strength: 2}), seed: seed);
      expect(fill.exercises.map((g) => g.exercise.name), contains('Back1'));
    }
  });

  test('unfilled reports each missing slot', () {
    final pool = [_ex('Only', role: 'strength')];
    final fill = _fill(pool, _f({SessionRole.strength: 3}));
    expect(fill.exercises.length, 1);
    expect(fill.unfilled, [SessionRole.strength, SessionRole.strength]);
  });

  test('empty formula and empty pool return an empty fill without throwing', () {
    final fill = _fill([], const SessionFormula([]));
    expect(fill.exercises, isEmpty);
    expect(fill.unfilled, isEmpty);
    expect(_fill([], _f({SessionRole.cardio: 2})).unfilled.length, 2);
  });

  test('pickReplacement returns same-role non-excluded exercise, else null', () {
    final a = _ex('A', role: 'core');
    final b = _ex('B', role: 'core');
    final c = _ex('C', role: 'cardio');
    final pick = pickReplacement(
      pool: [a, b, c],
      excludeExerciseIds: {a.id},
      availableEquipment: const {},
      role: SessionRole.core,
      level: FitnessLevel.beginner,
      random: Random(1),
    );
    expect(pick?.exercise.id, b.id);
    expect(
      pickReplacement(
        pool: [a, b, c],
        excludeExerciseIds: {a.id, b.id},
        availableEquipment: const {},
        role: SessionRole.core,
        level: FitnessLevel.beginner,
      ),
      isNull,
    );
  });

  group('prescribe', () {
    test('strength intermediate non-hold is 3x10 rest 60', () {
      final g = prescribe(_ex('X', role: 'strength'), SessionRole.strength, FitnessLevel.intermediate);
      expect([g.sets, g.reps, g.durationSec, g.restSec], [3, 10, null, 60]);
    });
    test('core advanced hold is 3 sets of 60s with no reps', () {
      final g = prescribe(_ex('X', role: 'core', hold: true), SessionRole.core, FitnessLevel.advanced);
      expect([g.sets, g.reps, g.durationSec], [3, null, 60]);
    });
    test('cardio beginner is 2 sets of 30s rest 30', () {
      final g = prescribe(_ex('X', role: 'cardio'), SessionRole.cardio, FitnessLevel.beginner);
      expect([g.sets, g.reps, g.durationSec, g.restSec], [2, null, 30, 30]);
    });
    test('mobility advanced is 1 set of 60s rest 15', () {
      final g = prescribe(_ex('X', role: 'mobility'), SessionRole.mobility, FitnessLevel.advanced);
      expect([g.sets, g.durationSec, g.restSec], [1, 60, 15]);
    });

    test('prescribe without jitter is unchanged', () {
      final g = prescribe(_ex('X', role: 'strength'), SessionRole.strength, FitnessLevel.beginner);
      expect([g.sets, g.reps, g.restSec], [2, 8, 60]);
    });
    test('jitter moves reps by at most 2 and never below 5', () {
      final strength = _ex('S', role: 'strength');
      final core = _ex('C', role: 'core');
      final seen = <int>{};
      for (var seed = 0; seed < 200; seed++) {
        seen.add(prescribe(strength, SessionRole.strength, FitnessLevel.beginner,
            jitter: Random(seed)).reps!);
        for (final level in FitnessLevel.values) {
          for (final e in [(strength, SessionRole.strength), (core, SessionRole.core)]) {
            expect(prescribe(e.$1, e.$2, level, jitter: Random(seed)).reps,
                greaterThanOrEqualTo(5));
          }
        }
      }
      expect(seen, {6, 8, 10});
    });
    test('jitter never changes sets, rest, holds or durations', () {
      final hold = _ex('H', role: 'core', hold: true);
      final cardio = _ex('K', role: 'cardio');
      final strength = _ex('S', role: 'strength');
      for (var seed = 0; seed < 20; seed++) {
        for (final c in [(hold, SessionRole.core), (cardio, SessionRole.cardio)]) {
          final a = prescribe(c.$1, c.$2, FitnessLevel.intermediate);
          final b = prescribe(c.$1, c.$2, FitnessLevel.intermediate, jitter: Random(seed));
          expect([b.sets, b.reps, b.durationSec, b.restSec],
              [a.sets, a.reps, a.durationSec, a.restSec]);
        }
        final a = prescribe(strength, SessionRole.strength, FitnessLevel.intermediate);
        final b = prescribe(strength, SessionRole.strength, FitnessLevel.intermediate,
            jitter: Random(seed));
        expect([b.sets, b.restSec, b.durationSec], [a.sets, a.restSec, a.durationSec]);
      }
    });
    test('non-strength blocks do not favor push/pull/legs exercises', () {
      final pool = [
        _ex('FB', role: 'warmup', muscles: 'full body'),
        _ex('SH', role: 'warmup', muscles: 'shoulders'),
      ];
      final picked = {
        for (var seed = 1; seed <= 30; seed++)
          _fill(pool, _f({SessionRole.warmup: 1}), seed: seed).exercises.first.exercise.name,
      };
      expect(picked, {'FB', 'SH'});
    });
    test('fillFormula output varies across seeds', () {
      final pool = [for (var i = 0; i < 4; i++) _ex('S$i', role: 'strength')];
      final reps = {
        for (var seed = 1; seed <= 30; seed++)
          _fill(pool, _f({SessionRole.strength: 1}), seed: seed).exercises.first.reps,
      };
      expect(reps.length, greaterThan(1));
    });
    test('warmup beginner is 1 set of 30s rest 10', () {
      final g = prescribe(_ex('X', role: 'warmup'), SessionRole.warmup, FitnessLevel.beginner);
      expect([g.sets, g.durationSec, g.restSec], [1, 30, 10]);
    });
  });

  test('strength block of 3 covers push, pull and legs when available', () {
    final pool = [
      for (final m in ['chest', 'shoulders', 'triceps', 'chest'])
        _ex('Push-$m', role: 'strength', muscles: m, equipment: 'dumbbell'),
      _ex('Pull', role: 'strength', muscles: 'back'),
      _ex('Leg', role: 'strength', muscles: 'quads'),
    ];
    for (var seed = 1; seed <= 20; seed++) {
      final fill = _fill(pool, _f({SessionRole.strength: 3}),
          equipment: {'dumbbell': 2}, seed: seed);
      expect(
        fill.exercises.map((g) => patternOf(g.exercise)).toSet(),
        {MovementPattern.push, MovementPattern.pull, MovementPattern.legs},
        reason: 'seed $seed',
      );
    }
  });

  test('single-pattern pool still fills', () {
    final pool = [for (var i = 0; i < 4; i++) _ex('Push$i', role: 'strength', muscles: 'chest')];
    final fill = _fill(pool, _f({SessionRole.strength: 3}));
    expect(fill.exercises.length, 3);
    expect(fill.unfilled, isEmpty);
  });

  test('count above pattern count repeats patterns without unfilling', () {
    final pool = [
      for (var i = 0; i < 2; i++) ...[
        _ex('Push$i', role: 'strength', muscles: 'chest'),
        _ex('Pull$i', role: 'strength', muscles: 'back'),
        _ex('Leg$i', role: 'strength', muscles: 'quads'),
      ],
    ];
    final fill = _fill(pool, _f({SessionRole.strength: 6}));
    expect(fill.exercises.length, 6);
    expect(fill.unfilled, isEmpty);
  });
}
