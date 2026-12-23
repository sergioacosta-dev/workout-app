import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/plan_lives.dart';
import 'package:workout_app/domain/plans.dart';
import 'package:workout_app/domain/session_formula.dart';

const _work = PlanStep(WorkoutType.fullBody, '30 min');

WorkoutPlan _plan(List<PlanStep> steps) =>
    WorkoutPlan(key: 't', name: 'T', blurb: '', steps: steps);

// Two weeks of workouts: two lives.
final _fortnight = _plan([for (var i = 0; i < 14; i++) _work]);

DateTime _at(int day, [int hour = 18]) => DateTime(2026, 1, 1 + day, hour);
final _start = _at(0, 9);

PlanState _play(
  WorkoutPlan plan,
  PlanMode mode,
  Map<int, List<int>> doneOnDays,
  int today,
) => playPlan(
  plan,
  mode,
  {
    for (final e in doneOnDays.entries)
      e.key: [for (final d in e.value) _at(d)],
  },
  startedAt: _start,
  now: _at(today),
);

/// Steps 0..n-1 finished on days 1..n, one a day.
Map<int, List<int>> _onTime(int n) => {
  for (var i = 0; i < n; i++) i: [i + 1],
};

void main() {
  test('a life for each week, at most three, only in Standard', () {
    expect(maxLivesFor(_fortnight, PlanMode.standard), 2);
    expect(maxLivesFor(_fortnight, PlanMode.hardcore), 0);
    expect(maxLivesFor(_fortnight, PlanMode.casual), 0);
    final month = _plan([for (var i = 0; i < 30; i++) _work]);
    expect(maxLivesFor(month, PlanMode.standard), kMaxLives);
  });

  test('a day is not missed until midnight has passed', () {
    expect(_play(_fortnight, PlanMode.standard, {}, 0).lives, 2);
    expect(_play(_fortnight, PlanMode.standard, {}, 1).lives, 2);
    expect(_play(_fortnight, PlanMode.standard, {}, 2).lives, 1);
  });

  test('on time costs nothing', () {
    final s = _play(_fortnight, PlanMode.standard, _onTime(5), 5);
    expect((s.lives, s.next, s.setbacks), (2, 5, 0));
  });

  test('a late workout costs a life for each missed day', () {
    final s = _play(_fortnight, PlanMode.standard, {
      0: [3],
    }, 3);
    expect((s.lives, s.next, s.setbacks), (0, 1, 0));
  });

  test('out of lives goes back to the start of that week, once per miss', () {
    // Ten days done on time, then three days away.
    final s = _play(_fortnight, PlanMode.standard, _onTime(10), 14);
    expect(s.next, 7);
    expect(s.done, {0, 1, 2, 3, 4, 5, 6});
    expect((s.lives, s.setbacks), (0, 1));
  });

  test('a long absence does not run away', () {
    final s = _play(_fortnight, PlanMode.standard, {}, 10);
    expect((s.next, s.lives), (0, 0));
    expect(s.setbacks, 7);
  });

  test('work from before a setback does not count again', () {
    final before = _onTime(10);
    // Step 7 was done on day 8, before the setback on day 13.
    final s = _play(_fortnight, PlanMode.standard, before, 14);
    expect(s.done.contains(7), isFalse);
    final redone = _play(_fortnight, PlanMode.standard, {
      ...before,
      7: [8, 14],
    }, 14);
    expect(redone.next, 8);
  });

  test('Hardcore goes back to Day 1 on the first missed day', () {
    final s = _play(_fortnight, PlanMode.hardcore, _onTime(3), 5);
    expect((s.next, s.setbacks, s.maxLives), (0, 1, 0));
  });

  test('seven on-time days earn a life back, never above the cap', () {
    final s = _play(_fortnight, PlanMode.standard, {
      0: [2],
      for (var i = 1; i <= 7; i++) i: [i + 2],
    }, 9);
    expect(s.next, 8);
    expect(s.lives, 2);
    expect(_play(_fortnight, PlanMode.standard, _onTime(14), 14).lives, 2);
  });

  test('rest days follow the plan rule and are never missed', () {
    final plan = _plan([_work, const PlanStep.rest(), _work]);
    expect(
      _play(plan, PlanMode.standard, {
        0: [1],
      }, 2).next,
      1,
    );
    final day3 = _play(plan, PlanMode.standard, {
      0: [1],
    }, 3);
    expect((day3.next, day3.lives), (2, 1));
    final day4 = _play(plan, PlanMode.standard, {
      0: [1],
    }, 4);
    expect(day4.lives, 0);
  });

  test('finishing every day ends the plan', () {
    final s = _play(_fortnight, PlanMode.standard, _onTime(14), 14);
    expect((s.next, s.done.length), (null, 14));
  });

  test('Casual gives what planProgress does, with no lives', () {
    final done = {
      0: [3],
      1: [9],
    };
    final casual = _play(_fortnight, PlanMode.casual, done, 12);
    final plain = planProgress(
      _fortnight,
      {0: _at(3), 1: _at(9)},
      startedAt: _start,
      now: _at(12),
    );
    expect(casual.done, plain.done);
    expect(casual.next, plain.next);
    expect((casual.lives, casual.maxLives, casual.setbacks), (0, 0, 0));
  });

  test('Standard matches planProgress while lives last', () {
    final done = {
      0: [1],
      1: [2],
      2: [4],
    };
    final s = _play(_fortnight, PlanMode.standard, done, 4);
    final plain = planProgress(
      _fortnight,
      {for (final e in done.entries) e.key: _at(e.value.first)},
      startedAt: _start,
      now: _at(4),
    );
    expect(s.done, plain.done);
    expect(s.next, plain.next);
  });

  test('an unknown mode key is Casual', () {
    expect(PlanMode.fromKey('nonsense'), PlanMode.casual);
    expect(PlanMode.fromKey(null), PlanMode.casual);
    expect(PlanMode.fromKey('hardcore'), PlanMode.hardcore);
  });
}
