import 'dart:math' show log;
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/stat_engine.dart';
import 'package:workout_app/domain/stat_mapping.dart';

ExercisesTableData _ex(String role, String muscles, {bool isHold = false}) =>
    ExercisesTableData(
      id: 1,
      name: 'x',
      muscleGroups: muscles,
      equipment: 'none',
      style: 'weightlifting',
      instructions: '',
      isHold: isHold,
      isPreset: true,
      requiredQty: 1,
      role: role,
      tier: 'beginner',
      progressesTo: null,
    );

final _now = DateTime(2026, 11, 23, 12);
final _push = _ex('strength', 'chest');

SetRecord _set(ExercisesTableData e,
        {int? reps, double? kg, int? hold, double ageDays = 0}) =>
    SetRecord(
      exercise: e,
      at: _now.subtract(Duration(minutes: (ageDays * 1440).round())),
      reps: reps,
      weightKg: kg,
      holdSec: hold,
    );

// Push sets whose raw score is [score] (bodyweight reps, push weight 1.0).
List<SetRecord> _pushScore(double score) =>
    [_set(_push, reps: score.round())];

void main() {
  test('non-finite weight counts as 0 load; stats and level stay finite', () {
    final base = setValue(_set(_push, reps: 10));
    for (final w in [double.nan, double.infinity, double.negativeInfinity]) {
      expect(setValue(_set(_push, reps: 10, kg: w)), base);
      final stats = computeStats([_set(_push, reps: 10, kg: w)], now: _now);
      expect(stats.values.every((v) => v.isFinite && v >= 0 && v <= 100),
          isTrue);
      expect(() => operatorLevel(stats, 1), returnsNormally);
    }
  });

  group('setValue', () {
    test('reps scale with weight', () {
      expect(setValue(_set(_push, reps: 10, kg: 20)), 20);
    });
    test('bodyweight reps', () {
      expect(setValue(_set(_push, reps: 10)), 10);
    });
    test('30 s hold is 10', () {
      expect(setValue(_set(_ex('core', 'core', isHold: true), hold: 30)), 10);
    });
    test('nulls are 0, not NaN', () {
      final v = setValue(_set(_push));
      expect(v, 0);
      expect(v.isNaN, isFalse);
      expect(setValue(_set(_push, kg: 50)), 0);
    });
    test('hold flag decides when both present', () {
      final hold = _ex('core', 'core', isHold: true);
      expect(setValue(_set(hold, reps: 99, hold: 30)), 10);
      expect(setValue(_set(_push, reps: 10, hold: 99)), 10);
    });
    test('flag and data disagree: falls back to what exists', () {
      expect(setValue(_set(_ex('core', 'core', isHold: true), reps: 12)), 12);
      expect(setValue(_set(_ex('cardio', 'legs'), hold: 30)), 10);
    });
  });

  group('computeStats', () {
    test('empty history is exactly 0 and all weak', () {
      final s = computeStats([], now: _now);
      expect(s.keys.toSet(), StatKind.values.toSet());
      expect(s.values.every((v) => v == 0), isTrue);
      expect(weakStats(s).toSet(), StatKind.values.toSet());
    });

    test('more volume raises a stat, never above 100', () {
      final a = computeStats(_pushScore(20), now: _now)[StatKind.push]!;
      final b = computeStats(_pushScore(60), now: _now)[StatKind.push]!;
      final c = computeStats(_pushScore(1e6), now: _now)[StatKind.push]!;
      expect(b, greaterThan(a));
      expect(c, lessThanOrEqualTo(100));
    });

    test('14-day-old set counts half as much', () {
      final fresh = _set(_push, reps: 40);
      final old = _set(_push, reps: 40, ageDays: 14);
      // stat = 100(1-e^(-s/K)); invert to compare raw scores.
      double score(SetRecord r) {
        final v = computeStats([r], now: _now)[StatKind.push]!;
        return -kStatScale[StatKind.push]! * _ln(1 - v / 100);
      }

      expect(score(old), closeTo(score(fresh) / 2, 1e-6));
    });

    test('future-dated set equals one at now', () {
      final at = computeStats([_set(_push, reps: 30)], now: _now);
      final future =
          computeStats([_set(_push, reps: 30, ageDays: -5)], now: _now);
      expect(future[StatKind.push], at[StatKind.push]);
    });

    test('higher stat loses more points over the same gap', () {
      double drop(int reps) {
        final h = [_set(_push, reps: reps)];
        final before = computeStats(h, now: _now)[StatKind.push]!;
        final after = computeStats(h,
            now: _now.add(const Duration(days: 14)))[StatKind.push]!;
        expect(after, lessThan(before));
        return before - after;
      }

      // Stats of ~80 and ~40 (K=40: 64 reps -> 80.1, 20 reps -> 39.3).
      expect(drop(64), greaterThan(drop(20)));
    });

    test('push-only history leaves pull at 0', () {
      final s = computeStats([_set(_push, reps: 50)], now: _now);
      expect(s[StatKind.pull], 0);
      expect(s[StatKind.push], greaterThan(0));
    });
  });

  group('calibration: one beginner week', () {
    // 3 sessions at ages 1, 3, 5 days. Per session (30 min "Stay active"
    // formula, beginner prescription): 2 strength exercises x 2 sets x 8 reps
    // (modelled as full-body: a third to each of push/pull/legs), 1 core
    // exercise x 2 x 12 reps, 2 cardio x 2 sets x 30 s, 1 mobility x 1 x 30 s.
    test('lands each stat in 40-60', () {
      final strength = _ex('strength', 'full body');
      final sets = <SetRecord>[];
      for (final age in [1.0, 3.0, 5.0]) {
        for (var i = 0; i < 4; i++) {
          sets.add(_set(strength, reps: 8, ageDays: age));
          sets.add(_set(_ex('cardio', 'legs'), hold: 30, ageDays: age));
        }
        for (var i = 0; i < 2; i++) {
          sets.add(_set(_ex('core', 'core'), reps: 12, ageDays: age));
        }
        sets.add(_set(_ex('mobility', 'hips'), hold: 30, ageDays: age));
      }
      final s = computeStats(sets, now: _now);
      for (final k in StatKind.values) {
        expect(s[k], inInclusiveRange(40, 60), reason: '$k = ${s[k]}');
      }
    });
  });

  group('flexibility per day', () {
    test('a long Recovery day counts like a 30 min Flexibility day', () {
      final stretch = _ex('mobility', 'hips');
      double flex(int sets, int hold) => computeStats([
        for (var i = 0; i < sets; i++) _set(stretch, hold: hold, ageDays: 1),
      ], now: _now)[StatKind.flex]!;
      // 7 moves x 2 rounds x 45 s against 6 moves x 1 round x 30 s.
      expect(flex(14, 45), closeTo(flex(6, 30), 1e-9));
      // Short days are not capped.
      expect(flex(2, 30), lessThan(flex(6, 30)));
    });

    test('two days of stretching still add up', () {
      final stretch = _ex('mobility', 'hips');
      final long = [
        for (var i = 0; i < 14; i++) _set(stretch, hold: 45, ageDays: 1),
      ];
      final both = [
        ...long,
        for (var i = 0; i < 14; i++) _set(stretch, hold: 45, ageDays: 3),
      ];
      expect(computeStats(both, now: _now)[StatKind.flex],
          greaterThan(computeStats(long, now: _now)[StatKind.flex]!));
    });
  });

  group('weakStats / weaknessOf', () {
    final m = {
      for (final k in StatKind.values) k: 80.0,
      StatKind.core: 10.0,
      StatKind.flex: 30.0,
      StatKind.push: 35.0,
    };
    test('below threshold, weakest first, 35 itself not weak', () {
      expect(weakStats(m), [StatKind.core, StatKind.flex]);
    });
    test('weakness is (35-v)/35 clamped', () {
      final w = weaknessOf(m);
      expect(w[StatKind.core], closeTo(25 / 35, 1e-9));
      expect(w[StatKind.push], 0);
      expect(w[StatKind.pull], 0);
      expect(weaknessOf({StatKind.push: 0})[StatKind.push], 1);
    });
  });

  group('operatorLevel', () {
    Map<StatKind, double> flat(double v) => {for (final k in StatKind.values) k: v};

    test('level >= 1, xp in [0,1)', () {
      for (final v in [0.0, 17.0, 50.0, 100.0]) {
        for (final n in [0, 1, 7, 500]) {
          final r = operatorLevel(flat(v), n);
          expect(r.level, greaterThanOrEqualTo(1));
          expect(r.xp, inInclusiveRange(0, 0.999999));
        }
      }
    });
    test('never decreases as stats or sessions rise', () {
      var prev = operatorLevel(flat(0), 0);
      double prevTotal = 0;
      for (var i = 0; i <= 200; i++) {
        final r = operatorLevel(flat(i * 0.5), i);
        final total = r.level + r.xp;
        expect(total, greaterThanOrEqualTo(prevTotal));
        expect(r.level, greaterThanOrEqualTo(prev.level));
        prev = r;
        prevTotal = total;
      }
    });
  });
}

double _ln(double x) => x <= 0 ? double.negativeInfinity : log(x);
