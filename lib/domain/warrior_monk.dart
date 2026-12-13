/// The written Shaolin ritual: the same moves in the same order every training
/// day, with longer holds and more reps each week. Pure Dart.
library;

import 'dart:math';

import 'plans.dart';
import 'session_formula.dart';

// One entry per week; the last is days 29 and 30.
const _time = ['30 min', '35 min', '40 min', '45 min', '50 min'];
const _stance = [30, 45, 60, 75, 90];
const _strike = [30, 40, 40, 45, 45];
const _sets = [3, 3, 4, 4, 4];
const _pushUps = [8, 10, 10, 12, 15];
const _squats = [12, 15, 15, 20, 25];
const _plank = [30, 40, 45, 60, 60];
const _stillness = [180, 240, 300, 360, 480];

/// A move on each side gets one set per side, every week.
const _perSide = 2;

List<PlanMove> _ritual(int w) => [
  const PlanMove('Seated Breathing', SessionRole.mobility,
      sets: 1, seconds: 120, restSec: 0),
  for (final name in [
    'Shoulder Rolls',
    'Arm Circles',
    'Hip Circles',
    'Leg Swings',
    'Ankle Circles',
  ])
    PlanMove(name, SessionRole.warmup, sets: 1, seconds: 30, restSec: 5),
  PlanMove('Horse Stance', SessionRole.strength,
      sets: _sets[w], seconds: _stance[w], restSec: 15),
  for (final name in ['Bow Stance', 'Crane Stance'])
    PlanMove(name, SessionRole.strength,
        sets: _perSide, perSide: true, seconds: _stance[w], restSec: 15),
  PlanMove('Horse Stance Punch', SessionRole.cardio,
      sets: _sets[w], seconds: _strike[w], restSec: 15),
  for (final name in ['Front Kick', 'Side Kick'])
    PlanMove(name, SessionRole.cardio,
        sets: _perSide, perSide: true, seconds: _strike[w], restSec: 15),
  PlanMove('Push-Up', SessionRole.strength,
      sets: _sets[w], reps: _pushUps[w], restSec: 30),
  PlanMove('Bodyweight Squat', SessionRole.strength,
      sets: _sets[w], reps: _squats[w], restSec: 30),
  PlanMove('Plank', SessionRole.core,
      sets: _sets[w], seconds: _plank[w], restSec: 30),
  PlanMove('Seated Stillness', SessionRole.mobility,
      sets: 1, seconds: _stillness[w], restSec: 0),
];

/// 30 days with every seventh day off.
List<PlanStep> warriorMonkSteps() => [
  for (var d = 0; d < 30; d++)
    if (d % 7 == 6)
      const PlanStep.rest()
    else
      PlanStep.ritual(_ritual(min(d ~/ 7, 4)), _time[min(d ~/ 7, 4)]),
];
