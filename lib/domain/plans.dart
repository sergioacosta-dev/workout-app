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
  const PlanStep(WorkoutType this.type, String this.time)
    : moves = null,
      isFinal = false;

  /// The workout a plan ends on.
  const PlanStep.finale(WorkoutType this.type, String this.time)
    : moves = null,
      isFinal = true;
  const PlanStep.ritual(List<PlanMove> this.moves, String this.time)
    : type = null,
      isFinal = false;
  const PlanStep.rest()
    : type = null,
      time = null,
      moves = null,
      isFinal = false;

  final WorkoutType? type;
  final String? time;
  final List<PlanMove>? moves;
  final bool isFinal;

  bool get isRest => type == null && moves == null;

  String get label => isRest
      ? 'Rest'
      : '${isFinal ? 'Final · ' : ''}${type?.label ?? 'Ritual'} · $time';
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

/// Swaps the last day of [steps] for a final workout.
List<PlanStep> _finale(List<PlanStep> steps, WorkoutType type, String time) => [
  ...steps.take(steps.length - 1),
  PlanStep.finale(type, time),
];

/// Makes the day before the last one a rest day.
List<PlanStep> _restBeforeLast(List<PlanStep> steps) => [
  ...steps.take(steps.length - 2),
  const PlanStep.rest(),
  steps.last,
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
    steps: _finale(
      _weeks(28, [_cardio, _full, null, _cardio, _lower, null, null], _stepUp),
      _full,
      '60 min+',
    ),
  ),
  WorkoutPlan(
    key: 'muscle_build',
    name: 'Muscle Build',
    blurb: 'Upper, lower and full body, three days a week.',
    steps: _finale(
      _weeks(42, [_upper, null, _lower, null, _full, null, null], _stepUp),
      _full,
      '60 min+',
    ),
  ),
  WorkoutPlan(
    key: 'kickstart',
    name: 'Beginner Kickstart',
    blurb: 'Three short sessions a week to get going.',
    steps: _finale(
      _weeks(14, [
        _full,
        null,
        _full,
        null,
        _full,
        null,
        null,
      ], (_) => '15 min'),
      _full,
      '30 min',
    ),
  ),
  WorkoutPlan(
    key: 'endurance',
    name: 'Endurance Builder',
    blurb: 'Three cardio days and one full body day.',
    steps: _finale(
      _restBeforeLast(
        _weeks(28, [
          _cardio,
          null,
          _cardio,
          _full,
          null,
          _cardio,
          null,
        ], _stepUp),
      ),
      _cardio,
      '60 min+',
    ),
  ),
  WorkoutPlan(
    key: 'flexibility',
    name: 'Flexibility Reset',
    blurb: 'Gentle stretching, five days a week.',
    steps: _finale(
      _weeks(14, [
        _stretch,
        _stretch,
        _stretch,
        null,
        _stretch,
        _stretch,
        null,
      ], (d) => d < 7 ? '15 min' : '30 min'),
      _stretch,
      '45 min',
    ),
  ),
  WorkoutPlan(
    key: 'warrior_monk',
    name: 'Warrior Monk',
    blurb:
        'The same ritual daily: breathe, stand, strike, condition, be still.',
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
DateTime planDay(DateTime t, [int plus = 0]) =>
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
  final today = planDay(now);
  var previous = planDay(startedAt);
  final lastWorkout = plan.steps.lastIndexWhere((s) => !s.isRest);
  for (var i = 0; i <= lastWorkout; i++) {
    if (plan.steps[i].isRest) {
      if (today.isBefore(planDay(previous, 2))) return (done: done, next: i);
      previous = planDay(previous, 1);
    } else {
      final when = finished[i];
      if (when == null) return (done: done, next: i);
      previous = planDay(when);
    }
    done.add(i);
  }
  return (done: done, next: null);
}
