import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/session_formula.dart';

int _count(SessionFormula f, SessionRole r) =>
    f.blocks.where((b) => b.role == r).fold(0, (s, b) => s + b.count);

void main() {
  test('time sets total', () {
    expect(defaultFormula(goal: 'Stay active', time: '15 min').totalCount, 4);
    expect(defaultFormula(goal: 'Stay active', time: '30 min').totalCount, 7);
    expect(defaultFormula(goal: 'Stay active', time: '45 min').totalCount, 10);
    expect(defaultFormula(goal: 'Stay active', time: '60 min+').totalCount, 13);
    expect(defaultFormula(goal: 'Stay active', time: '??').totalCount, 7);
  });

  test('warmup block only when total >= 7', () {
    final short = defaultFormula(goal: 'Stay active', time: '15 min');
    expect(short.blocks.any((b) => b.role == SessionRole.warmup), isFalse);
    final long = defaultFormula(goal: 'Stay active', time: '30 min');
    expect(long.blocks.first.role, SessionRole.warmup);
    expect(long.blocks.first.count, 1);
  });

  test('block order is warmup, cardio, strength, core, mobility, zeros omitted', () {
    final f = defaultFormula(goal: 'Build muscle', time: '45 min');
    const order = SessionRole.values;
    final idx = f.blocks.map((b) => order.indexOf(b.role)).toList();
    expect(idx, orderedEquals([...idx]..sort()));
    expect(f.blocks.every((b) => b.count > 0), isTrue);
    expect(f.blocks.last.role, SessionRole.mobility);
  });

  test('Stay active at 30 min', () {
    final f = defaultFormula(goal: 'Stay active', time: '30 min');
    expect(_count(f, SessionRole.warmup), 1);
    expect(_count(f, SessionRole.cardio), 2);
    expect(_count(f, SessionRole.strength), 2);
    expect(_count(f, SessionRole.core), 1);
    expect(_count(f, SessionRole.mobility), 1);
  });

  test('goal tilts the mix', () {
    final muscle = defaultFormula(goal: 'Build muscle', time: '45 min');
    final lose = defaultFormula(goal: 'Lose weight', time: '45 min');
    expect(_count(muscle, SessionRole.strength), greaterThan(_count(lose, SessionRole.strength)));
    expect(_count(lose, SessionRole.cardio), greaterThan(_count(muscle, SessionRole.cardio)));
  });

  test('unknown goal behaves like Stay active', () {
    final a = defaultFormula(goal: 'nonsense', time: '45 min');
    final b = defaultFormula(goal: 'Stay active', time: '45 min');
    expect(a.blocks.map((x) => '${x.role}${x.count}'),
        orderedEquals(b.blocks.map((x) => '${x.role}${x.count}')));
  });

  test('counts sum to the time total for every goal and time', () {
    const goals = ['Build muscle', 'Lose weight', 'Improve endurance', 'Stay active', 'Reduce stress', 'Improve flexibility'];
    const times = {'15 min': 4, '30 min': 7, '45 min': 10, '60 min+': 13};
    for (final g in goals) {
      times.forEach((t, total) {
        expect(defaultFormula(goal: g, time: t).totalCount, total, reason: '$g $t');
      });
    }
  });

  test('levelFromProfile maps known and unknown values', () {
    expect(levelFromProfile('Intermediate'), FitnessLevel.intermediate);
    expect(levelFromProfile('advanced'), FitnessLevel.advanced);
    expect(levelFromProfile(''), FitnessLevel.beginner);
    expect(levelFromProfile('???'), FitnessLevel.beginner);
  });
}
