import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/plan_levels.dart';
import 'package:workout_app/domain/plans.dart';

void main() {
  test('reps and holds gain 10% a level, rounded up, to level 5', () {
    expect([for (var l = 1; l <= 5; l++) scaleForLevel(10, l)],
        [10, 11, 12, 13, 14]);
    expect(scaleForLevel(8, 1), 8);
    expect(scaleForLevel(8, 2), 9); // 8.8
  });

  test('sessions get one step longer from level 4', () {
    expect(timeAtLevel('30 min', 3), '30 min');
    expect(timeAtLevel('15 min', 4), '30 min');
    expect(timeAtLevel('30 min', 5), '45 min');
    expect(timeAtLevel('45 min', 4), '60 min+');
    expect(timeAtLevel('60 min+', 4), '60 min+');
  });

  test('a ritual adds a set only to two-sided-free multi-set moves', () {
    final day = planByKey('warrior_monk')!.steps.first;
    int sets(int level, String name) =>
        movesAtLevel(day.moves!, level).firstWhere((m) => m.name == name).sets;
    expect(sets(3, 'Push-Up'), 3);
    expect(sets(4, 'Push-Up'), 4);
    expect(sets(4, 'Horse Stance'), 4);
    expect(sets(4, 'Bow Stance'), 2);
    expect(sets(4, 'Front Kick'), 2);
    expect(sets(4, 'Seated Breathing'), 1);
    final push = movesAtLevel(day.moves!, 2).firstWhere((m) => m.name == 'Push-Up');
    expect(push.reps, 9);
    expect(stepLabel(day, 4), 'Ritual · 40 min');
  });

  test('a run counts with every day done and 80% of its sets', () {
    bool counts(Map<int, (int, int)> steps) =>
        runCounted(workoutSteps: {0, 2}, sets: steps);
    expect(counts({0: (10, 10), 2: (10, 6)}), isTrue); // 16 of 20
    expect(counts({0: (10, 10), 2: (10, 5)}), isFalse);
    expect(counts({0: (10, 10)}), isFalse); // a day missing
  });
}
