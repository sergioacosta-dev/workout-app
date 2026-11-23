import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/session_formula.dart';
import 'package:workout_app/domain/session_generator.dart';
import 'package:workout_app/domain/stat_mapping.dart';

void main() {
  late AppDatabase db;
  late List<ExercisesTableData> pool;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    pool = await db.exerciseDao.getAllExercises();
  });
  tearDown(() => db.close());

  const runs = 50;
  const equip = {'dumbbells': 2, 'resistance bands': 1, 'kettlebell': 1, 'bench': 1};
  final formula = defaultFormula(goal: 'Build muscle', time: '30 min');

  // The 'Build muscle' formula has 3 strength slots, and the pattern bonus (4)
  // already spends them on push/pull/legs, so weakness has no headroom there
  // (PULL share is 1/3 either way). A 6-slot strength block runs past the
  // pattern variety, which is where the weakness bonus decides.
  final wide = SessionFormula([FormulaBlock(SessionRole.strength, 6)]);

  List<GeneratedExercise> strengthPicks(
    Map<StatKind, double>? weakness, {
    SessionFormula? f,
  }) => [
    for (var seed = 1; seed <= runs; seed++)
      ...fillFormula(
        pool: pool,
        formula: f ?? formula,
        availableEquipment: equip,
        level: FitnessLevel.beginner,
        random: Random(seed),
        weakness: weakness,
      ).exercises.where((g) => g.role == SessionRole.strength),
  ];

  double pullShare(Map<StatKind, double>? weakness, {SessionFormula? f}) {
    final picks = strengthPicks(weakness, f: f);
    final pull = picks
        .where((g) => statWeights(g.exercise)[StatKind.pull] != null)
        .length;
    return pull / picks.length;
  }

  test('pull weakness raises the share of PULL strength slots', () {
    final base = pullShare(null, f: wide);
    final biased = pullShare({StatKind.pull: 1.0}, f: wide);
    // ignore: avoid_print
    print('PULL share: null=$base weakness=$biased');
    expect(biased, greaterThan(base));
  });

  test('pull weakness never lowers PULL share on the 3-slot formula', () {
    expect(
      pullShare({StatKind.pull: 1.0}),
      greaterThanOrEqualTo(pullShare(null)),
    );
  });

  test('empty weakness map equals null', () {
    final a = strengthPicks(null).map((g) => g.exercise.id).toList();
    final b = strengthPicks(const {}).map((g) => g.exercise.id).toList();
    expect(b, a);
  });

  test('all-zero stats (all weaknesses 1.0) keep variety within 10%', () {
    Set<int> distinct(Map<StatKind, double>? w) => {
      for (var seed = 1; seed <= runs; seed++)
        ...fillFormula(
          pool: pool,
          formula: formula,
          availableEquipment: const {},
          level: FitnessLevel.beginner,
          random: Random(seed),
          weakness: w,
        ).exercises.map((g) => g.exercise.id),
    };
    final base = distinct(null).length;
    final all = distinct({for (final k in StatKind.values) k: 1.0}).length;
    expect((all - base).abs(), lessThanOrEqualTo(base * 0.1));
  });

  test('weighted sessions stay filled and cover pull and legs', () {
    for (var seed = 1; seed <= 20; seed++) {
      final fill = fillFormula(
        pool: pool,
        formula: formula,
        availableEquipment: const {},
        level: FitnessLevel.beginner,
        random: Random(seed),
        weakness: {StatKind.pull: 1.0, StatKind.legs: 0.5},
      );
      expect(fill.unfilled, isEmpty, reason: 'seed $seed');
      final stats = {
        for (final g in fill.exercises)
          if (g.role == SessionRole.strength)
            ...statWeights(g.exercise).keys,
      };
      expect(stats, contains(StatKind.pull), reason: 'seed $seed');
      expect(stats, contains(StatKind.legs), reason: 'seed $seed');
    }
  });
}
