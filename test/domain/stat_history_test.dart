import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/stat_engine.dart';
import 'package:workout_app/domain/stat_history.dart';
import 'package:workout_app/domain/stat_mapping.dart';

const _ex = ExercisesTableData(
  id: 1, name: 'Push-up', muscleGroups: 'chest', equipment: 'none',
  style: 'weightlifting', instructions: '', isHold: false, isPreset: true,
  role: 'strength', tier: 'beginner', requiredQty: 1,
);

final now = DateTime(2026, 12, 16, 12);
DateTime ago(int days) => now.subtract(Duration(days: days));
SetRecord set_(int daysAgo) =>
    SetRecord(exercise: _ex, at: ago(daysAgo), reps: 20);

void main() {
  test('twelve weekly points, oldest first, ending now', () {
    final p = statHistory(const [], const [], now: now);
    expect(p.length, 12);
    expect(p.last.at, now);
    expect(p.first.at, ago(77));
    expect(p[7].at, ago(28));
    expect(p.last.stats.values, everyElement(0));
  });

  test('the last point is what the stats screen computes', () {
    final sets = [set_(1), set_(40), set_(120)];
    final prior = StartingPrior(level: 2, at: ago(20));
    final p = statHistory(sets, [prior], now: now);
    expect(p.last.stats,
        computeStats([set_(1), set_(40)], now: now, prior: prior));
  });

  test('a later set does not change an earlier point', () {
    final a = statHistory([set_(40)], const [], now: now);
    final b = statHistory([set_(40), set_(0)], const [], now: now);
    expect(b[7].stats, a[7].stats);
    expect(b.last.stats, isNot(a.last.stats));
  });

  test('each point has its own 90 day window', () {
    final p = statHistory([set_(120)], const [], now: now);
    expect(p.first.stats[StatKind.push], greaterThan(0));
    expect(p.last.stats[StatKind.push], 0);
  });

  test('a point ignores a starting level taken after it', () {
    final p = statHistory(
        const [], [StartingPrior(level: 3, at: ago(10))], now: now);
    expect(p[7].stats.values, everyElement(0));
    expect(p.last.stats[StatKind.push], greaterThan(0));
  });

  test('each point uses the newest starting level at or before it', () {
    final old = StartingPrior(level: 1, at: ago(60));
    final newer = StartingPrior(level: 4, at: ago(10));
    final p = statHistory(const [], [old, newer], now: now);
    expect(p[7].stats, computeStats(const [], now: ago(28), prior: old));
    expect(p.last.stats, computeStats(const [], now: now, prior: newer));
  });
}
