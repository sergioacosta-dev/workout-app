import 'dart:math';

import '../data/database.dart';
import 'assessment_ladder.dart';
import 'equipment_needs.dart';
import 'stat_mapping.dart';

/// How far back logged sets count toward the stats.
const int kStatsLookbackDays = 90;

/// Stats below this read as "weak" and steer the generator.
const double kWeakThreshold = 35;

/// A set loses half its weight every this many days.
const double kHalfLifeDays = 14;

/// Per-stat K in `stat = 100 * (1 - e^(-score / K))`.
///
/// Calibration: one beginner week = 3 sessions at ages 1, 3, 5 days (decay
/// factors 0.952 + 0.862 + 0.781 = 2.595) of the default 30-minute formula at
/// the beginner prescription (see `_prescriptions` in session_generator.dart).
/// A stat of 50 needs score = K * ln 2 = 0.693 K, so K = weekScore / 0.693:
///  - PUSH/PULL/LEGS: 2 strength exercises x 2 sets x 8 reps = 32 reps per
///    session, a third per stat = 10.67 -> 27.7 per week -> K = 40.
///  - CORE: 1 exercise x 2 x 12 reps = 24 -> 62.3 per week -> K = 90.
///  - STAM: 2 cardio x 2 sets x 30 s hold (10 each) = 40 -> 103.8 -> K = 150.
///  - FLEX: 1 mobility x 1 set x 30 s = 10 -> 25.9 -> K = 38.
/// Cardio minutes are not logged, so STAM counts reps/holds only.
const Map<StatKind, double> kStatScale = {
  StatKind.push: 40,
  StatKind.pull: 40,
  StatKind.legs: 40,
  StatKind.core: 90,
  StatKind.stam: 150,
  StatKind.flex: 38,
};

/// The most flexibility score one day can add: a 30 min beginner Flexibility
/// session (6 moves x 30 s hold / 3). Stretching longer the same day, as a
/// Recovery session does, does not buy more.
const double kFlexDailyCap = 60;

/// One logged set, as the engine sees it.
class SetRecord {
  const SetRecord({
    required this.exercise,
    required this.at,
    this.reps,
    this.weightKg,
    this.holdSec,
  });

  final ExercisesTableData exercise;
  final DateTime at;
  final int? reps;
  final double? weightKg;
  final int? holdSec;
}

/// `reps x (1 + weightKg / 20)`; a hold is `holdSec / 3` reps-equivalent.
/// Nulls count as 0. When both reps and holdSec exist, the exercise's isHold
/// flag decides; when the flag's own field is missing, the other is used.
double setValue(SetRecord s) {
  final reps = max(0, s.reps ?? 0).toDouble();
  // A long machine effort must not swamp stamina: 4 minutes count like the one
  // beginner cardio slot (2 x 30 s) it replaces.
  final perPoint = isCardioMachine(s.exercise) ? 12 : 3;
  final hold = max(0, s.holdSec ?? 0) / perPoint;
  final base = s.exercise.isHold
      ? (s.holdSec != null ? hold : reps)
      : (s.reps != null ? reps : hold);
  final w = s.weightKg;
  // A NaN/infinite weight (e.g. typed "NaN") must not poison the stat.
  final load = (w != null && w.isFinite) ? max(0.0, w) : 0.0;
  return base * (1 + load / 20);
}

/// A starting level from the assessment: it adds to every stat the score
/// that would read [kStartingStat] for [level], fading from [at] like any set.
class StartingPrior {
  const StartingPrior({required this.level, required this.at});
  final int level;
  final DateTime at;
}

double _ageDays(DateTime now, DateTime at) =>
    max(0.0, now.difference(at).inMicroseconds / 8.64e10);

/// All six stats in 0..100. Older sets count `0.5^(ageDays / kHalfLifeDays)`;
/// age is clamped to >= 0 so future-dated sets cannot inflate a stat.
Map<StatKind, double> computeStats(
  List<SetRecord> sets, {
  required DateTime now,
  StartingPrior? prior,
}) {
  final score = {for (final k in StatKind.values) k: 0.0};
  if (prior != null) {
    final start = kStartingStat[prior.level];
    if (start == null) {
      throw ArgumentError.value(prior.level, 'level', 'unknown assessment level');
    }
    final fade = pow(0.5, _ageDays(now, prior.at) / kHalfLifeDays);
    for (final k in StatKind.values) {
      score[k] = -kStatScale[k]! * log(1 - start / 100) * fade;
    }
  }
  // Flexibility is gathered per day (undecayed), capped, then decayed.
  final flexByDay = <DateTime, ({double raw, DateTime at})>{};
  for (final s in sets) {
    final value = setValue(s);
    statWeights(s.exercise).forEach((k, w) {
      if (k == StatKind.flex) {
        final day = DateTime(s.at.year, s.at.month, s.at.day);
        final seen = flexByDay[day];
        flexByDay[day] = (
          raw: (seen?.raw ?? 0) + value * w,
          at: seen == null || s.at.isAfter(seen.at) ? s.at : seen.at,
        );
      } else {
        score[k] = score[k]! + value * w * pow(0.5, _ageDays(now, s.at) / kHalfLifeDays);
      }
    });
  }
  for (final d in flexByDay.values) {
    score[StatKind.flex] = score[StatKind.flex]! +
        min(d.raw, kFlexDailyCap) * pow(0.5, _ageDays(now, d.at) / kHalfLifeDays);
  }
  return {
    for (final k in StatKind.values)
      k: 100 * (1 - exp(-score[k]! / kStatScale[k]!)),
  };
}

/// Stats under [kWeakThreshold], weakest first.
List<StatKind> weakStats(Map<StatKind, double> stats) =>
    (stats.entries.where((e) => e.value < kWeakThreshold).toList()
          ..sort((a, b) => a.value.compareTo(b.value)))
        .map((e) => e.key)
        .toList();

/// `(threshold - v) / threshold` clamped to 0..1 per stat.
Map<StatKind, double> weaknessOf(Map<StatKind, double> stats) => {
  for (final e in stats.entries)
    e.key: ((kWeakThreshold - e.value) / kWeakThreshold).clamp(0.0, 1.0),
};

/// Derived, never stored. points = 10 per session + sum of the six stats
/// (max 600); level = 1 + floor(points / 100); xp = fraction into the level.
/// Both only rise as stats or sessions rise.
({int level, double xp}) operatorLevel(
  Map<StatKind, double> stats,
  int sessionCount,
) {
  final points =
      10 * max(0, sessionCount) + stats.values.fold(0.0, (a, b) => a + b);
  final level = points ~/ 100;
  return (level: 1 + level, xp: points / 100 - level);
}
