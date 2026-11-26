import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/owned_equipment.dart';
import 'package:workout_app/domain/practice_plan.dart';
import 'package:workout_app/domain/weight_units.dart';

void main() {
  PracticeMode mode(String role, {bool hold = false, bool timer = false}) =>
      practiceMode(role: role, isHold: hold, timerOnly: timer);

  test('mode comes from role, hold and timerOnly', () {
    expect(mode('strength'), PracticeMode.paced);
    expect(mode('core'), PracticeMode.paced);
    expect(mode('strength', hold: true), PracticeMode.timer);
    expect(mode('strength', timer: true), PracticeMode.timer);
    for (final role in ['mobility', 'cardio', 'warmup']) {
      expect(mode(role), PracticeMode.timer, reason: role);
    }
  });

  List<List<PracticeStep>> paced({bool oneSided = false, bool lift = false}) =>
      practiceScript(
        mode: PracticeMode.paced,
        oneSided: oneSided,
        startsWithLift: lift,
      );

  test('paced script: get ready, then five lower-hold-lift reps', () {
    final sides = paced();
    expect(sides, hasLength(1));
    final steps = sides.single;
    expect(steps, hasLength(16));
    expect(steps.first, const PracticeStep(PracticePhase.ready, 5));
    expect(steps.sublist(1, 4), const [
      PracticeStep(PracticePhase.lower, 3, 1),
      PracticeStep(PracticePhase.hold, 1, 1),
      PracticeStep(PracticePhase.lift, 1, 1),
    ]);
    expect(steps.last.rep, 5);
  });

  test('lifting reps start with the lift', () {
    expect(paced(lift: true).single.sublist(1, 4), const [
      PracticeStep(PracticePhase.lift, 1, 1),
      PracticeStep(PracticePhase.hold, 1, 1),
      PracticeStep(PracticePhase.lower, 3, 1),
    ]);
  });

  test('one-sided gives two identical sides, each with a get ready', () {
    final sides = paced(oneSided: true);
    expect(sides, hasLength(2));
    expect(sides[0], sides[1]);
    expect(sides[1].first.phase, PracticePhase.ready);
  });

  test('timer script clamps the chosen seconds', () {
    List<PracticeStep> timer(int s) => practiceScript(
      mode: PracticeMode.timer,
      oneSided: false,
      startsWithLift: false,
      timerSeconds: s,
    ).single;
    expect(timer(30), const [
      PracticeStep(PracticePhase.ready, 5),
      PracticeStep(PracticePhase.timed, 30),
    ]);
    expect(timer(3).last.seconds, 10);
    expect(timer(500).last.seconds, 120);
  });

  test('cursor ticks through the steps and ends with null', () {
    const steps = [
      PracticeStep(PracticePhase.ready, 5),
      PracticeStep(PracticePhase.timed, 10),
    ];
    PracticeCursor? c = PracticeCursor.start(steps);
    for (var i = 0; i < 5; i++) {
      c = c!.tick(steps);
    }
    expect((c!.index, c.remaining), (1, 10));
    for (var i = 0; i < 10; i++) {
      c = c!.tick(steps);
    }
    expect(c, isNull);
  });

  String? advice(
    String equipment, {
    int qty = 1,
    OwnedEquipment owned = const OwnedEquipment(),
  }) => weightAdvice(equipment: equipment, requiredQty: qty, owned: owned);

  test('dumbbell advice picks the lightest weight owned enough of', () {
    final owned = OwnedEquipment(dumbbellsKg: {11.34: 2, 4.54: 1});
    expect(
      advice('dumbbells', owned: owned),
      'Use your 10 lb dumbbell, or no weight.',
    );
    expect(
      advice('dumbbells', qty: 2, owned: owned),
      'Use your 25 lb dumbbells, or no weight.',
    );
    expect(
      advice('dumbbells', owned: owned.copyWith(unit: WeightUnit.kg)),
      'Use your 4.5 kg dumbbell, or no weight.',
    );
  });

  test('dumbbell advice falls back when nothing qualifies', () {
    const generic = 'Use your lightest load, or no weight.';
    expect(advice('dumbbells'), generic);
    expect(
      advice('dumbbells', qty: 2, owned: OwnedEquipment(dumbbellsKg: {5.0: 1})),
      generic,
    );
  });

  test('other loadable equipment, and none for the rest', () {
    expect(advice('barbell'), 'Use the lightest load, or an empty bar.');
    expect(advice('kettlebell'), 'Use your lightest kettlebell.');
    expect(advice('medicine ball'), 'Use your lightest medicine ball.');
    expect(advice('resistance bands'), 'Use your lightest band.');
    for (final e in [
      'none',
      'yoga mat',
      'chair',
      'bench',
      'pull-up bar',
      'jump rope',
      'doorframe',
      'sturdy table',
    ]) {
      expect(advice(e), isNull, reason: e);
    }
  });
}
