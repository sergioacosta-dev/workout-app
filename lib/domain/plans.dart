/// Ready-made workout plans and how far a user is through one. Pure Dart.
library;

import 'session_formula.dart';
import 'warrior_monk.dart';

/// One written exercise of a ritual day: [reps] or [seconds], never both.
class PlanMove {
  const PlanMove(
    this.name,
    this.role, {
    required this.sets,
    this.reps,
    this.seconds,
    required this.restSec,
    this.perSide = false,
  });

  /// A preset exercise name.
  final String name;
  final SessionRole role;
  final int sets;
  final int? reps;
  final int? seconds;
  final int restSec;

  /// One set for each side.
  final bool perSide;
}

/// One day of a plan: a generated workout of [type] lasting [time], a written
/// ritual of [moves], or rest.
class PlanStep {
  const PlanStep(WorkoutType this.type, String this.time) : moves = null;
  const PlanStep.ritual(List<PlanMove> this.moves, String this.time)
    : type = null;
  const PlanStep.rest() : type = null, time = null, moves = null;

  final WorkoutType? type;
  final String? time;
  final List<PlanMove>? moves;

  bool get isRest => type == null && moves == null;

  String get label => isRest ? 'Rest' : '${type?.label ?? 'Ritual'} · $time';
}

class WorkoutPlan {
  const WorkoutPlan({
    required this.key,
    required this.name,
    required this.blurb,
    required this.steps,
  });

  /// Stored in the database, so never change one.
  final String key;
  final String name;
  final String blurb;
  final List<PlanStep> steps;
}

const _full = WorkoutType.fullBody;
const _upper = WorkoutType.upperBody;
const _lower = WorkoutType.lowerBody;
const _core = WorkoutType.core;
const _cardio = WorkoutType.cardio;
const _stretch = WorkoutType.stretch;

/// Repeats [week] (null is rest) for [days] days. [time] gets the day index.
List<PlanStep> _weeks(
  int days,
  List<WorkoutType?> week,
  String Function(int day) time,
) => [
  for (var d = 0; d < days; d++)
    if (week[d % week.length] case final type?)
      PlanStep(type, time(d))
    else
      const PlanStep.rest(),
];

/// 30 minutes for two weeks, then 45.
String _stepUp(int day) => day < 14 ? '30 min' : '45 min';

final List<WorkoutPlan> kPlans = [
  WorkoutPlan(
    key: 'challenge30',
    name: '30-Day Challenge',
    blurb: 'A bit of everything, getting longer every ten days.',
    steps: _weeks(
      30,
      [_full, _cardio, _upper, null, _lower, _core, null],
      (d) => d < 10
          ? '15 min'
          : d < 20
          ? '30 min'
          : '45 min',
    ),
  ),
  WorkoutPlan(
    key: 'fat_burn',
    name: 'Fat Burn',
    blurb: 'Cardio and big movements, four days a week.',
    steps: _weeks(
      28,
      [_cardio, _full, null, _cardio, _lower, null, null],
      _stepUp,
    ),
  ),
  WorkoutPlan(
    key: 'muscle_build',
    name: 'Muscle Build',
    blurb: 'Upper, lower and full body, three days a week.',
    steps: _weeks(
      42,
      [_upper, null, _lower, null, _full, null, null],
      _stepUp,
    ),
  ),
  WorkoutPlan(
    key: 'kickstart',
    name: 'Beginner Kickstart',
    blurb: 'Three short sessions a week to get going.',
    steps: _weeks(
      14,
      [_full, null, _full, null, _full, null, null],
      (_) => '15 min',
    ),
  ),
  WorkoutPlan(
    key: 'endurance',
    name: 'Endurance Builder',
    blurb: 'Three cardio days and one full body day.',
    steps: _weeks(
      28,
      [_cardio, null, _cardio, _full, null, _cardio, null],
      _stepUp,
    ),
  ),
  WorkoutPlan(
    key: 'flexibility',
    name: 'Flexibility Reset',
    blurb: 'Gentle stretching, five days a week.',
    steps: _weeks(
      14,
      [_stretch, _stretch, _stretch, null, _stretch, _stretch, null],
      (d) => d < 7 ? '15 min' : '30 min',
    ),
  ),
  WorkoutPlan(
    key: 'warrior_monk',
    name: 'Warrior Monk',
    blurb: 'The same ritual daily: breathe, stand, strike, condition, be still.',
    steps: warriorMonkSteps(),
  ),
];

WorkoutPlan? planByKey(String key) {
  for (final p in kPlans) {
    if (p.key == key) return p;
  }
  return null;
}

/// Calendar-day arithmetic that ignores time of day and clock changes.
DateTime _day(DateTime t, [int plus = 0]) =>
    DateTime.utc(t.year, t.month, t.day + plus);

/// Which steps are done and which is next. [finished] maps a step index to
/// when its workout was completed. Missed days simply wait. A rest day is done
/// once a whole calendar day has passed after the step before it. [next] is
/// null when no workout is left.
({Set<int> done, int? next}) planProgress(
  WorkoutPlan plan,
  Map<int, DateTime> finished, {
  required DateTime startedAt,
  required DateTime now,
}) {
  final done = <int>{};
  final today = _day(now);
  var previous = _day(startedAt);
  final lastWorkout = plan.steps.lastIndexWhere((s) => !s.isRest);
  for (var i = 0; i <= lastWorkout; i++) {
    if (plan.steps[i].isRest) {
      if (today.isBefore(_day(previous, 2))) return (done: done, next: i);
      previous = _day(previous, 1);
    } else {
      final when = finished[i];
      if (when == null) return (done: done, next: i);
      previous = _day(when);
    }
    done.add(i);
  }
  return (done: done, next: null);
}
