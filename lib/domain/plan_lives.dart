/// Lives: what missing days costs inside a plan. Pure Dart.
library;

import 'dart:math';

import 'plans.dart';

/// How strict a run is. Stored by [name], so never rename one.
enum PlanMode {
  casual('Casual'),
  standard('Standard'),
  hardcore('Hardcore');

  const PlanMode(this.label);
  final String label;

  /// An unknown or missing key is a run from before modes: Casual.
  static PlanMode fromKey(String? key) =>
      values.firstWhere((m) => m.name == key, orElse: () => PlanMode.casual);
}

/// Most lives a Standard run holds.
const kMaxLives = 3;

/// On-time days that earn one life back.
const kDaysPerLife = 7;

/// Plans count their days in weeks of this length when sending you back.
const _week = 7;

/// A life for each week of the plan, up to [kMaxLives]. Only Standard has any.
int maxLivesFor(WorkoutPlan plan, PlanMode mode) => mode == PlanMode.standard
    ? min(kMaxLives, (plan.steps.length / _week).ceil())
    : 0;

typedef PlanState = ({
  Set<int> done,
  int? next,
  int lives,
  int maxLives,
  int setbacks,
});

/// Replays a run day by day. [completions] maps a step to every day a workout
/// for it was finished. A day with a workout due and nothing done is missed
/// once midnight has passed; it costs a life. With none left, Standard goes
/// back to the start of that week and Hardcore to Day 1, and the days done
/// since then must be done again. [PlanState.setbacks] counts those missed
/// days. Staying on time for [kDaysPerLife] steps earns a life back. Casual
/// has no lives and gives exactly what [planProgress] does.
PlanState playPlan(
  WorkoutPlan plan,
  PlanMode mode,
  Map<int, List<DateTime>> completions, {
  required DateTime startedAt,
  required DateTime now,
}) {
  final cap = maxLivesFor(plan, mode);
  if (mode == PlanMode.casual) {
    final p = planProgress(
      plan,
      {
        for (final e in completions.entries)
          if (e.value.isNotEmpty)
            e.key: e.value.reduce((a, b) => a.isBefore(b) ? a : b),
      },
      startedAt: startedAt,
      now: now,
    );
    return (done: p.done, next: p.next, lives: 0, maxLives: 0, setbacks: 0);
  }

  final days = {
    for (final e in completions.entries)
      e.key: [for (final t in e.value) planDay(t)]..sort(),
  };
  final today = planDay(now);
  final lastWorkout = plan.steps.lastIndexWhere((s) => !s.isRest);
  var pos = 0;
  var lives = cap;
  var streak = 0;
  var setbacks = 0;
  var prev = planDay(startedAt);
  // Work done on or before this day belongs to a run that was set back.
  var after = DateTime.utc(0);

  void onTime() {
    if (++streak < kDaysPerLife) return;
    streak = 0;
    lives = min(cap, lives + 1);
  }

  while (pos <= lastWorkout) {
    if (plan.steps[pos].isRest) {
      if (today.isBefore(planDay(prev, 2))) break;
      prev = planDay(prev, 1);
      pos++;
      onTime();
      continue;
    }
    final due = planDay(prev, 1);
    DateTime? when;
    for (final d in days[pos] ?? const <DateTime>[]) {
      if (d.isAfter(after) && !d.isBefore(prev)) {
        when = d;
        break;
      }
    }
    var sentBack = false;
    for (var m = due; m.isBefore(when ?? today); m = planDay(m, 1)) {
      streak = 0;
      if (lives > 0) {
        lives--;
        continue;
      }
      setbacks++;
      pos = mode == PlanMode.hardcore ? 0 : pos ~/ _week * _week;
      prev = after = m;
      sentBack = true;
      break;
    }
    if (sentBack) continue;
    if (when == null) break;
    if (!when.isAfter(due)) onTime();
    prev = when;
    pos++;
  }
  return (
    done: {for (var i = 0; i < pos; i++) i},
    next: pos <= lastWorkout ? pos : null,
    lives: lives,
    maxLives: cap,
    setbacks: setbacks,
  );
}
