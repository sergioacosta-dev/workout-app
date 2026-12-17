import 'dart:math';

import 'stat_engine.dart';

/// Kilograms moved by one set: the logged weight is per dumbbell, so a pair
/// counts twice. Bodyweight moves nothing.
double liftedKg(SetRecord s) {
  final reps = s.reps ?? 0;
  final kg = s.weightKg ?? 0;
  if (reps <= 0 || !kg.isFinite || kg <= 0) return 0;
  return reps * kg * (s.exercise.requiredQty == 2 ? 2 : 1);
}

/// Twelve 7-day blocks ending at [now], oldest first.
List<({double kg, int sets})> weeklyVolume(
  List<SetRecord> sets, {
  required DateTime now,
}) {
  const week = Duration(days: 7);
  return [
    for (var k = 11; k >= 0; k--)
      () {
        final end = now.subtract(week * k);
        final start = end.subtract(week);
        var kg = 0.0;
        var n = 0;
        for (final s in sets) {
          if (s.at.isAfter(start) && !s.at.isAfter(end)) {
            kg += liftedKg(s);
            n++;
          }
        }
        return (kg: kg, sets: n);
      }(),
  ];
}

enum BestKind { weight, hold, reps }

class PersonalBest {
  const PersonalBest({
    required this.exercise,
    required this.kind,
    required this.value,
    this.reps,
    required this.lastDone,
    required this.history,
  });

  final String exercise;
  final BestKind kind;

  /// Kilograms, seconds or reps, as [kind] says.
  final double value;

  /// Most reps done at [value], for [BestKind.weight]; null if none logged.
  final int? reps;
  final DateTime lastDone;

  /// The best of each session, oldest first.
  final List<({DateTime at, double value})> history;
}

/// One headline best per exercise, most recently done first.
List<PersonalBest> personalBests(List<SetRecord> sets) {
  final byName = <String, List<SetRecord>>{};
  for (final s in sets) {
    (byName[s.exercise.name] ??= []).add(s);
  }
  final out = <PersonalBest>[];
  byName.forEach((name, mine) {
    double weight(SetRecord s) {
      final w = s.weightKg ?? 0;
      return w.isFinite && w > 0 ? w : 0;
    }

    final kind = mine.any((s) => weight(s) > 0)
        ? BestKind.weight
        : mine.first.exercise.isHold && mine.any((s) => (s.holdSec ?? 0) > 0)
        ? BestKind.hold
        : BestKind.reps;
    double measure(SetRecord s) => switch (kind) {
      BestKind.weight => weight(s),
      BestKind.hold => (s.holdSec ?? 0).toDouble(),
      BestKind.reps => (s.reps ?? 0).toDouble(),
    };
    final value = mine.map(measure).reduce(max);
    if (value <= 0) return;
    final perSession = <DateTime, double>{};
    for (final s in mine) {
      if (measure(s) > 0) {
        perSession[s.at] = max(perSession[s.at] ?? 0, measure(s));
      }
    }
    final history = [
      for (final e in perSession.entries) (at: e.key, value: e.value),
    ]..sort((a, b) => a.at.compareTo(b.at));
    // A timed carry is weighted but logs no reps.
    final reps = kind != BestKind.weight
        ? 0
        : mine
              .where((s) => weight(s) == value)
              .map((s) => s.reps ?? 0)
              .reduce(max);
    out.add(PersonalBest(
      exercise: name,
      kind: kind,
      value: value,
      reps: reps > 0 ? reps : null,
      lastDone: history.last.at,
      history: history,
    ));
  });
  return out..sort((a, b) {
    final byDate = b.lastDone.compareTo(a.lastDone);
    return byDate != 0 ? byDate : a.exercise.compareTo(b.exercise);
  });
}

class GridDay {
  const GridDay({
    required this.day,
    required this.sets,
    required this.trained,
    required this.future,
  });

  final DateTime day;
  final int sets;
  final bool trained;
  final bool future;
}

DateTime _date(DateTime t) => DateTime(t.year, t.month, t.day);

/// 13 Monday-first weeks, the last holding [now]. Days are stepped on the
/// calendar, not by 24 hours, so daylight saving cannot skip or repeat one.
List<GridDay> trainingGrid(
  List<SetRecord> sets,
  List<DateTime> completed, {
  required DateTime now,
}) {
  final today = _date(now);
  final counts = <DateTime, int>{};
  for (final s in sets) {
    counts.update(_date(s.at), (n) => n + 1, ifAbsent: () => 1);
  }
  final trained = {for (final t in completed) _date(t)};
  final firstDay = today.day - (today.weekday - 1) - 12 * 7;
  return [
    for (var i = 0; i < 91; i++)
      () {
        final day = DateTime(today.year, today.month, firstDay + i);
        return GridDay(
          day: day,
          sets: counts[day] ?? 0,
          trained: trained.contains(day),
          future: day.isAfter(today),
        );
      }(),
  ];
}

({int sessions, int sets, double liftedKg}) recentTotals(
  List<SetRecord> sets,
  List<DateTime> completed, {
  required DateTime since,
}) {
  final recent = sets.where((s) => !s.at.isBefore(since)).toList();
  return (
    sessions: completed.where((t) => !t.isBefore(since)).length,
    sets: recent.length,
    liftedKg: recent.fold(0.0, (a, s) => a + liftedKg(s)),
  );
}
