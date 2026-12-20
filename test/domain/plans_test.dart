import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/plans.dart';
import 'package:workout_app/domain/session_formula.dart';
import 'package:workout_app/domain/session_generator.dart';

PlanStep get _w => const PlanStep(WorkoutType.fullBody, '15 min');
const _r = PlanStep.rest();

WorkoutPlan _plan(List<PlanStep> steps) =>
    WorkoutPlan(key: 't', name: 'T', blurb: '', steps: steps);

void main() {
  test('seven plans with the designed lengths', () {
    expect({for (final p in kPlans) p.key: p.steps.length}, {
      'challenge30': 30,
      'fat_burn': 28,
      'muscle_build': 42,
      'kickstart': 14,
      'endurance': 28,
      'flexibility': 14,
      'warrior_monk': 30,
    });
    for (final p in kPlans) {
      expect(p.steps.first.isRest, isFalse, reason: p.name);
      for (final s in p.steps.where((s) => s.type != null)) {
        expect(
            ['15 min', '30 min', '45 min', if (s.isFinal) '60 min+'],
            contains(s.time));
      }
    }
    expect(planByKey('fat_burn')!.name, 'Fat Burn');
    expect(planByKey('gone'), isNull);
  });

  test('plans end on a longer final workout after a rest day', () {
    const finals = {
      'kickstart': 'Final · Full Body · 30 min',
      'fat_burn': 'Final · Full Body · 60 min+',
      'muscle_build': 'Final · Full Body · 60 min+',
      'endurance': 'Final · Cardio · 60 min+',
      'flexibility': 'Final · Flexibility · 45 min',
    };
    for (final MapEntry(:key, value: label) in finals.entries) {
      final steps = planByKey(key)!.steps;
      expect(steps.last.label.toLowerCase(), label.toLowerCase(), reason: key);
      // Stretching needs no recovery day before it.
      if (key != 'flexibility') {
        expect(steps[steps.length - 2].isRest, isTrue, reason: key);
      }
    }
    for (final p in kPlans) {
      expect(p.steps.last.isRest, isFalse, reason: p.name);
    }
  });

  test('later days are longer where the design says so', () {
    final challenge = planByKey('challenge30')!.steps;
    expect(challenge[0].time, '15 min');
    expect(challenge[11].time, '30 min');
    expect(challenge[21].time, '45 min');
    expect(planByKey('fat_burn')!.steps[14].time, '45 min');
    expect(planByKey('flexibility')!.steps[7].time, '30 min');
  });

  test('every workout day fills for a beginner with no equipment', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await seedExercises(db);
    final pool = await db.exerciseDao.getAllExercises();
    for (final plan in kPlans) {
      for (final step in plan.steps.where((s) => s.type != null)) {
        final fill = fillFormula(
          pool: pool,
          formula: defaultFormula(
              goal: 'Build muscle', time: step.time!, type: step.type!),
          availableEquipment: const {},
          level: FitnessLevel.beginner,
          type: step.type!,
          random: Random(1),
        );
        expect(fill.unfilled, isEmpty,
            reason: '${plan.name} ${step.type!.label} ${step.time}');
      }
    }
  });

  test('warrior monk: rest weekly, same order, harder each week', () {
    final s = planByKey('warrior_monk')!.steps;
    expect([
      for (var i = 0; i < 30; i++)
        if (s[i].isRest) i + 1,
    ], [7, 14, 21, 28]);
    final names = s[0].moves!.map((m) => m.name).toList();
    expect(names, hasLength(16));
    for (final d in s.where((d) => !d.isRest)) {
      expect(d.moves!.map((m) => m.name), names);
    }
    PlanMove horse(int i) =>
        s[i].moves!.firstWhere((m) => m.name == 'Horse Stance');
    expect([
      for (final i in [0, 7, 14, 21, 28]) (horse(i).sets, horse(i).seconds),
    ], [(3, 30), (3, 45), (4, 60), (4, 75), (4, 90)]);
    expect(s[0].label, 'Ritual · 30 min');
    expect(s[29].label, 'Ritual · 50 min');
    expect(s[6].label, 'Rest');
  });

  test('every ritual move is a preset that needs no equipment', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await seedExercises(db);
    final pool = await db.exerciseDao.getAllExercises();
    final moves = planByKey('warrior_monk')!
        .steps
        .expand((s) => s.moves ?? const <PlanMove>[]);
    for (final m in moves) {
      final e = pool.firstWhere((e) => e.name == m.name);
      expect(e.equipment, 'none', reason: m.name);
      expect(e.role, m.role.name, reason: m.name);
      expect((m.reps == null) != (m.seconds == null), isTrue, reason: m.name);
    }
  });

  group('progress', () {
    // 2026-11-30 is a Monday, one day before a month end.
    final monday = DateTime(2026, 11, 30, 18);
    DateTime day(int n) => DateTime(2026, 11, 30 + n, 7);

    test('a new run starts at the first day', () {
      final p = planProgress(_plan([_w, _w]), {},
          startedAt: monday, now: monday);
      expect(p.next, 0);
      expect(p.done, isEmpty);
    });

    test('missed days wait', () {
      final p = planProgress(_plan([_w, _w, _w]), {0: monday},
          startedAt: monday, now: day(20));
      expect(p.next, 1);
      expect(p.done, {0});
    });

    test('a rest day takes a whole day, across a month end', () {
      final plan = _plan([_w, _r, _w]);
      final onTuesday =
          planProgress(plan, {0: monday}, startedAt: monday, now: day(1));
      expect(onTuesday.next, 1);
      final onWednesday =
          planProgress(plan, {0: monday}, startedAt: monday, now: day(2));
      expect(onWednesday.next, 2);
      expect(onWednesday.done, {0, 1});
    });

    test('two rest days in a row take two days', () {
      final plan = _plan([_w, _r, _r, _w]);
      expect(
          planProgress(plan, {0: monday}, startedAt: monday, now: day(2)).next,
          2);
      expect(
          planProgress(plan, {0: monday}, startedAt: monday, now: day(3)).next,
          3);
    });

    test('finished when no workout day is left, even with rest after', () {
      final p = planProgress(_plan([_w, _r]), {0: monday},
          startedAt: monday, now: monday);
      expect(p.next, isNull);
    });
  });
}
