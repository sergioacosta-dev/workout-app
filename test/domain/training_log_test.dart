import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/stat_engine.dart';
import 'package:workout_app/domain/training_log.dart';

ExercisesTableData ex(String name, {bool isHold = false, int qty = 1}) =>
    ExercisesTableData(
      id: 1, name: name, muscleGroups: 'chest', equipment: 'none',
      style: 'weightlifting', instructions: '', isHold: isHold, isPreset: true,
      role: 'strength', tier: 'beginner', requiredQty: qty,
    );

final now = DateTime(2026, 12, 16, 12); // a Wednesday

SetRecord rec(String name, int daysAgo,
        {int? reps, double? kg, int? hold, bool isHold = false, int qty = 1}) =>
    SetRecord(
      exercise: ex(name, isHold: isHold, qty: qty),
      at: DateTime(2026, 12, 16 - daysAgo, 12),
      reps: reps,
      weightKg: kg,
      holdSec: hold,
    );

void main() {
  test('lifted weight doubles for pairs and ignores bodyweight', () {
    expect(liftedKg(rec('a', 0, reps: 10, kg: 10, qty: 2)), 200);
    expect(liftedKg(rec('a', 0, reps: 10, kg: 10)), 100);
    expect(liftedKg(rec('a', 0, reps: 10)), 0);
    expect(liftedKg(rec('a', 0, reps: 10, kg: double.nan)), 0);
    expect(liftedKg(rec('a', 0, reps: -3, kg: 10)), 0);
  });

  test('volume is twelve 7-day blocks ending now', () {
    final v = weeklyVolume(
        [rec('a', 0, reps: 1, kg: 5), rec('a', 7, reps: 1, kg: 3),
         rec('a', 100, reps: 1, kg: 9)],
        now: now);
    expect(v.length, 12);
    expect(v[11], (kg: 5.0, sets: 1));
    expect(v[10], (kg: 3.0, sets: 1));
    expect(v.fold(0, (a, b) => a + b.sets), 2);
  });

  test('a weighted exercise bests on weight, then reps', () {
    final b = personalBests([
      rec('Press', 9, reps: 8, kg: 10),
      rec('Press', 2, reps: 6, kg: 12),
      rec('Press', 2, reps: 9, kg: 12),
    ]).single;
    expect((b.kind, b.value, b.reps), (BestKind.weight, 12, 9));
    expect(b.history.map((h) => h.value), [10, 12]);
    expect(b.lastDone, DateTime(2026, 12, 14, 12));
  });

  test('a weighted timed carry has a weight best and no rep count', () {
    final b = personalBests(
        [rec('Carry', 1, kg: 16, hold: 40, isHold: true)]).single;
    expect((b.kind, b.value, b.reps), (BestKind.weight, 16, null));
  });

  test('holds and reps have their own kind, newest first, no zeros', () {
    final b = personalBests([
      rec('Plank', 3, hold: 75, isHold: true),
      rec('Push-up', 1, reps: 24),
      rec('Nothing', 0, reps: 0),
    ]);
    expect(b.map((x) => x.exercise), ['Push-up', 'Plank']);
    expect((b[0].kind, b[0].value), (BestKind.reps, 24));
    expect((b[1].kind, b[1].value), (BestKind.hold, 75));
  });

  test('the grid is 13 Monday-first weeks ending this week', () {
    final g = trainingGrid(
        [rec('a', 0, reps: 1)], [DateTime(2026, 12, 16, 9), DateTime(2026, 12, 15, 9)],
        now: now);
    expect(g.length, 91);
    expect(g.first.day.weekday, DateTime.monday);
    final today = g.singleWhere((d) => d.day == DateTime(2026, 12, 16));
    expect((today.sets, today.trained, today.future), (1, true, false));
    final yesterday = g.singleWhere((d) => d.day == DateTime(2026, 12, 15));
    expect((yesterday.sets, yesterday.trained), (0, true));
    expect(g.where((d) => d.future).length, 4); // Thu to Sun
  });

  test('grid days stay distinct across a daylight saving change', () {
    final g = trainingGrid(const [], const [], now: DateTime(2027, 4, 1, 0, 30));
    final keys = {for (final d in g) (d.day.year, d.day.month, d.day.day)};
    expect(keys.length, 91);
    expect(g.every((d) => d.day.hour == 0), isTrue);
  });

  test('totals count only what is inside the window', () {
    final t = recentTotals(
        [rec('a', 1, reps: 10, kg: 10), rec('a', 100, reps: 10, kg: 10)],
        [DateTime(2026, 12, 15), DateTime(2026, 9, 1)],
        since: DateTime(2026, 9, 17));
    expect(t, (sessions: 1, sets: 1, liftedKg: 100.0));
  });
}
