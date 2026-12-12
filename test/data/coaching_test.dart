import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/coaching/cardio_coaching.dart';
import 'package:workout_app/data/coaching/coaching_library.dart';
import 'package:workout_app/data/coaching/core_coaching.dart';
import 'package:workout_app/data/coaching/gym_dumbbell_coaching.dart';
import 'package:workout_app/data/coaching/gym_barbell_coaching.dart';
import 'package:workout_app/data/coaching/gym_cable_coaching.dart';
import 'package:workout_app/data/coaching/gym_machine_coaching.dart';
import 'package:workout_app/data/coaching/gym_gear_coaching.dart';
import 'package:workout_app/data/coaching/gym_other_coaching.dart';
import 'package:workout_app/data/coaching/gym_strength_coaching.dart';
import 'package:workout_app/data/coaching/mobility_coaching.dart';
import 'package:workout_app/data/coaching/shaolin_coaching.dart';
import 'package:workout_app/data/coaching/strength_accessory_coaching.dart';
import 'package:workout_app/data/coaching/stretch_upper_coaching.dart';
import 'package:workout_app/data/coaching/strength_bodyweight_coaching.dart';
import 'package:workout_app/data/coaching/strength_dumbbell_coaching.dart';
import 'package:workout_app/data/coaching/strength_equipment_coaching.dart';
import 'package:workout_app/data/coaching/strength_lower_coaching.dart';
import 'package:workout_app/data/coaching/strength_support_coaching.dart';
import 'package:workout_app/data/coaching/warmup_coaching.dart';
import 'package:workout_app/data/seed/exercises/cardio_exercises.dart';
import 'package:workout_app/data/seed/exercises/core_exercises.dart';
import 'package:workout_app/data/seed/exercises/mobility_exercises.dart';
import 'package:workout_app/data/seed/exercises/strength_exercises.dart';
import 'package:workout_app/data/seed/exercises/warmup_exercises.dart';

const _samples = [
  'Barbell Squat',
  'Dumbbell Bench Press',
  'Dumbbell Row',
  'Push-Up',
  'Wall Sit',
  'Crunch',
  'Plank',
  'Hip Flexor Stretch',
  'High Knees',
  'Arm Circles',
];

void main() {
  final presetNames = [
    ...warmupExercises,
    ...cardioExercises,
    ...strengthExercises,
    ...coreExercises,
    ...mobilityExercises,
  ].map((e) => e.name.value).toSet();

  test('every coaching key is a real preset name', () {
    expect(kCoaching.keys.where((k) => !presetNames.contains(k)), isEmpty);
  });

  test('every record is complete and within limits', () {
    for (final e in kCoaching.entries) {
      final c = e.value;
      expect(c.setup.length, inInclusiveRange(2, 4), reason: e.key);
      expect(c.steps.length, inInclusiveRange(3, 5), reason: e.key);
      expect(c.breathing.trim(), isNotEmpty, reason: e.key);
      expect(c.cues.length, inInclusiveRange(1, 2), reason: e.key);
      expect(c.cues.every((q) => q.length <= 40), isTrue, reason: e.key);
      expect(c.mistakes.length, inInclusiveRange(2, 4), reason: e.key);
      for (final m in c.mistakes) {
        expect(m.question, endsWith('?'), reason: e.key);
        expect(
          [m.mistake, m.fix].every((s) => s.trim().isNotEmpty),
          isTrue,
          reason: e.key,
        );
      }
    }
  });

  test('map spreads lose no entries to duplicate keys', () {
    const parts = [
      strengthDumbbellCoaching,
      strengthBodyweightCoaching,
      strengthLowerCoaching,
      strengthSupportCoaching,
      strengthAccessoryCoaching,
      stretchUpperCoaching,
      strengthEquipmentCoaching,
      coreCoaching,
      mobilityCoaching,
      cardioCoaching,
      warmupCoaching,
      gymStrengthCoaching,
      gymOtherCoaching,
      gymDumbbellCoaching,
      gymBarbellCoaching,
      gymCableCoaching,
      gymMachineCoaching,
      gymGearCoaching,
      shaolinCoaching,
    ];
    expect(kCoaching.length, parts.fold<int>(0, (n, m) => n + m.length));
  });

  test('the ten samples are present with their flags', () {
    expect(kCoaching.keys, containsAll(_samples));
    expect(kCoaching['Dumbbell Row']!.oneSided, isTrue);
    expect(kCoaching['Dumbbell Row']!.startsWithLift, isTrue);
    expect(kCoaching['Crunch']!.startsWithLift, isTrue);
    expect(kCoaching['Hip Flexor Stretch']!.oneSided, isTrue);
    expect(kCoaching['Barbell Squat']!.startsWithLift, isFalse);
  });

  // The workout screen shows the preset text, so it must not contradict the
  // coaching.
  test('workout instructions agree with the coaching', () {
    String text(String name) => strengthExercises
        .firstWhere((e) => e.name.value == name)
        .instructions
        .value;
    expect(text('Barbell Squat'), contains('whole foot'));
    expect(text('Barbell Squat'), isNot(contains('heels')));
    expect(text('Push-Up'), contains('just above the floor'));
    expect(text('Push-Up'), isNot(contains('to floor')));
  });

  test('every preset has coaching', () {
    expect(presetNames.difference(kCoaching.keys.toSet()), isEmpty);
  });

  // Wherever the app asks for a rep count, it must say what one rep is.
  test('every rep-counted preset says what one rep is', () {
    final missing = [
      for (final e in [...strengthExercises, ...coreExercises])
        if (!(e.isHold.present && e.isHold.value) &&
            kCoaching[e.name.value]?.repLine == null)
          e.name.value,
    ];
    expect(missing, isEmpty);
  });

  test('alternating moves count each side as one rep', () {
    for (final name in ['Plank Shoulder Tap', 'Reverse Lunge', 'Bird Dog']) {
      expect(kCoaching[name]!.repLine, contains('Each side counts'),
          reason: name);
    }
    expect(kCoaching['Dumbbell Row']!.repLine,
        endsWith('Do the target on each side, and log the reps for one side.'));
  });

  test('safety-relevant preset text agrees with the coaching', () {
    String text(String name) => [
      ...cardioExercises,
      ...mobilityExercises,
      ...coreExercises,
    ].firstWhere((e) => e.name.value == name).instructions.value;
    expect(text('Medicine Ball Slam'), contains('face back'));
    expect(text('Pigeon Pose'), isNot(contains('parallel to mat edge')));
    expect(text('Pigeon Pose'), contains('knee hurts'));
    expect(text('Russian Twist'), contains('only if you can stay steady'));
  });
}
