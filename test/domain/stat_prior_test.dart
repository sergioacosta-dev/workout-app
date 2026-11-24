import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/stat_engine.dart';
import 'package:workout_app/domain/stat_mapping.dart';

ExercisesTableData _ex() => ExercisesTableData(
      id: 1,
      name: 'x',
      muscleGroups: 'chest',
      equipment: 'none',
      style: 'weightlifting',
      instructions: '',
      isHold: false,
      isPreset: true,
      requiredQty: 1,
      role: 'strength',
      tier: 'beginner',
      progressesTo: null,
    );

final _now = DateTime(2026, 11, 24, 12);

void main() {
  test('a level-3 prior alone puts every stat at 35', () {
    final stats = computeStats(const [],
        now: _now, prior: StartingPrior(level: 3, at: _now));
    for (final k in StatKind.values) {
      expect(stats[k], closeTo(35, 0.01), reason: '$k');
    }
  });

  test('the prior fades by the half-life rule and never goes below 0', () {
    final at14 = computeStats(const [],
        now: _now,
        prior: StartingPrior(
            level: 3, at: _now.subtract(const Duration(days: 14))));
    final fresh = computeStats(const [],
        now: _now, prior: StartingPrior(level: 3, at: _now));
    for (final k in StatKind.values) {
      expect(at14[k], lessThan(fresh[k]!));
      expect(at14[k], greaterThan(0));
    }
    final ancient = computeStats(const [],
        now: _now,
        prior: StartingPrior(
            level: 3, at: _now.subtract(const Duration(days: 3650))));
    expect(ancient.values.every((v) => v >= 0 && v < 0.01), isTrue);
  });

  test('prior plus sets adds the scores', () {
    final sets = [
      SetRecord(exercise: _ex(), at: _now, reps: 10),
    ];
    final withPrior = computeStats(sets,
        now: _now, prior: StartingPrior(level: 3, at: _now));
    final without = computeStats(sets, now: _now);
    expect(withPrior[StatKind.push], greaterThan(35));
    expect(withPrior[StatKind.push], greaterThan(without[StatKind.push]!));
    expect(withPrior[StatKind.pull], closeTo(35, 0.01));
  });

  test('a prior dated after now is not larger than one at now', () {
    final future = computeStats(const [],
        now: _now,
        prior: StartingPrior(
            level: 3, at: _now.add(const Duration(days: 30))));
    for (final k in StatKind.values) {
      expect(future[k], closeTo(35, 0.01));
    }
  });

  test('no prior leaves stats exactly as before', () {
    final sets = [SetRecord(exercise: _ex(), at: _now, reps: 10)];
    expect(computeStats(sets, now: _now),
        computeStats(sets, now: _now, prior: null));
    expect(computeStats(const [], now: _now).values, everyElement(0));
  });

  test('an unknown prior level is rejected', () {
    expect(
      () => computeStats(const [],
          now: _now, prior: StartingPrior(level: 9, at: _now)),
      throwsArgumentError,
    );
  });
}
