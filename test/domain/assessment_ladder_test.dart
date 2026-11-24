import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/assessment_ladder.dart';

LadderStep step(List<(int, int)> run) =>
    nextStep([for (final (l, r) in run) AssessmentAttempt(l, r)]);

void main() {
  test('constants: five levels and starting stats 10, 22, 35, 48, 60', () {
    expect(kAssessmentLevels, 5);
    expect(kStartingStat, {1: 10.0, 2: 22.0, 3: 35.0, 4: 48.0, 5: 60.0});
  });

  test('just right settles at that level', () {
    final s = step([(2, 3)]);
    expect(s.settledLevel, 2);
    expect(s.nextLevel, isNull);
  });

  test('too easy offers the next level up', () {
    expect(step([(2, 1)]).nextLevel, 3);
    expect(step([(2, 2)]).nextLevel, 3);
  });

  test('too hard offers the next level down', () {
    expect(step([(3, 4)]).nextLevel, 2);
    expect(step([(3, 5)]).nextLevel, 2);
  });

  test('easy at the top settles at the top', () {
    expect(step([(5, 1)]).settledLevel, 5);
  });

  test('hard at level 1 settles at level 1', () {
    expect(step([(1, 4)]).settledLevel, 1);
    expect(step([(1, 5)]).settledLevel, 1);
  });

  test('easy then hard settles at the easy level', () {
    expect(step([(2, 1), (3, 5)]).settledLevel, 2);
  });

  test('hard then easy settles at the easy (lower) level', () {
    expect(step([(3, 5), (2, 1)]).settledLevel, 2);
  });

  test('hard then hard keeps going down', () {
    expect(step([(3, 5), (2, 4)]).nextLevel, 1);
  });

  test('easy then easy keeps going up', () {
    expect(step([(2, 1), (3, 2)]).nextLevel, 4);
  });

  test('ratings outside 1-5 throw', () {
    expect(() => step([(2, 0)]), throwsArgumentError);
    expect(() => step([(2, 6)]), throwsArgumentError);
    expect(() => step([(0, 3)]), throwsArgumentError);
    expect(() => step([(6, 3)]), throwsArgumentError);
  });

  test('an empty run offers the start level', () {
    expect(levelToOffer(const []), 1);
    expect(levelToOffer(const [], startLevel: 3), 3);
  });

  test('levelToOffer is null once settled and the next level otherwise', () {
    expect(levelToOffer([const AssessmentAttempt(2, 3)]), isNull);
    expect(levelToOffer([const AssessmentAttempt(2, 1)]), 3);
  });

  test('every rating sequence terminates within 5 attempts, never revisiting',
      () {
    var runs = 0;
    void walk(List<AssessmentAttempt> run) {
      final s = nextStep(run);
      expect((s.nextLevel == null) != (s.settledLevel == null), isTrue,
          reason: 'exactly one of next/settled for $run');
      if (s.settledLevel != null) {
        expect(s.settledLevel, inInclusiveRange(1, kAssessmentLevels));
        expect(run.length, lessThanOrEqualTo(kAssessmentLevels));
        runs++;
        return;
      }
      final next = s.nextLevel!;
      expect(next, inInclusiveRange(1, kAssessmentLevels));
      expect(run.map((a) => a.level), isNot(contains(next)),
          reason: 'revisited $next in $run');
      expect(run.length, lessThan(kAssessmentLevels));
      for (var r = 1; r <= 5; r++) {
        walk([...run, AssessmentAttempt(next, r)]);
      }
    }

    for (var start = 1; start <= kAssessmentLevels; start++) {
      for (var r = 1; r <= 5; r++) {
        walk([AssessmentAttempt(start, r)]);
      }
    }
    expect(runs, greaterThan(100));
  });
}
