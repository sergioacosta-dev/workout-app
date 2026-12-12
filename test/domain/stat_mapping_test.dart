import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/stat_mapping.dart';

ExercisesTableData _ex(String role, String muscles) => ExercisesTableData(
      id: 1,
      name: 'x',
      muscleGroups: muscles,
      equipment: 'none',
      style: 'weightlifting',
      instructions: '',
      isHold: false,
      isPreset: true,
      requiredQty: 1,
      role: role,
      tier: 'beginner',
      progressesTo: null,
    );

void main() {
  test('sitting still earns no stats', () {
    for (final n in ['Seated Breathing', 'Seated Stillness']) {
      final e = _ex('mobility', 'core').copyWith(name: n, isHold: true);
      expect(statWeights(e), isEmpty, reason: n);
    }
  });

  test('abs tag maps to core', () {
    expect(statWeights(_ex('strength', 'abs')), {StatKind.core: 1.0});
  });

  test('cardio role maps to stam only, ignoring tags', () {
    expect(statWeights(_ex('cardio', 'quads,chest')), {StatKind.stam: 1.0});
  });

  test('mobility role maps to flex only, ignoring tags', () {
    expect(statWeights(_ex('mobility', 'chest,back')), {StatKind.flex: 1.0});
  });

  test('core role maps to core only', () {
    expect(statWeights(_ex('core', 'quads')), {StatKind.core: 1.0});
  });

  test('push tags map to push', () {
    expect(statWeights(_ex('strength', 'chest,triceps,shoulders')),
        {StatKind.push: 1.0});
  });

  test('mixed tags split per tag', () {
    final w = statWeights(_ex('strength', 'quads,glutes,back'));
    expect(w.keys.toSet(), {StatKind.legs, StatKind.pull});
    expect(w[StatKind.legs], closeTo(2 / 3, 1e-9));
    expect(w[StatKind.pull], closeTo(1 / 3, 1e-9));
  });

  test('full body splits a third each to push, pull, legs', () {
    final w = statWeights(_ex('warmup', 'full body'));
    for (final k in [StatKind.push, StatKind.pull, StatKind.legs]) {
      expect(w[k], closeTo(1 / 3, 1e-9));
    }
    expect(w.length, 3);
  });

  test('lower back maps to core, tokens trimmed and lowercased', () {
    expect(statWeights(_ex('strength', ' Lower Back ')), {StatKind.core: 1.0});
  });

  test('core tag on a strength exercise maps to core', () {
    expect(statWeights(_ex('strength', 'core,chest')),
        {StatKind.core: 0.5, StatKind.push: 0.5});
  });

  test('unmapped or instruction-text tags give an empty map', () {
    expect(statWeights(_ex('strength', 'chest to the floor and press up')),
        isEmpty);
    expect(statWeights(_ex('strength', '')), isEmpty);
  });

  test('weights sum to 1.0 or are empty', () {
    for (final tags in ['chest,back,quads,lower back', 'full body,chest', 'x']) {
      final w = statWeights(_ex('strength', tags));
      if (w.isNotEmpty) {
        expect(w.values.reduce((a, b) => a + b), closeTo(1.0, 1e-9));
      }
    }
  });

  test('every seeded exercise maps to at least one stat', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await seedExercises(db);
    final all = await db.exerciseDao.getAllExercises();
    final unmapped = [
      for (final e in all)
        if (statWeights(e).isEmpty && !const {'Seated Breathing', 'Seated Stillness'}.contains(e.name))
          '${e.name} [${e.muscleGroups}]',
    ];
    expect(unmapped, isEmpty, reason: 'unmapped: $unmapped');
  });
}
