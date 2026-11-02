import '../../database.dart';
import '../exercise_seed_helper.dart';

final List<ExercisesTableCompanion> warmupExercises = [
  presetExercise(
    'Jumping Jack',
    'full body',
    'none',
    'cardio',
    'Jump feet wide while raising arms overhead. Return to start.',
    role: 'warmup',
  ),
  presetExercise(
    'Arm Circles',
    'shoulders',
    'none',
    'stretching',
    'Extend arms to the sides and draw slow circles, small then large. Reverse direction.',
    role: 'warmup',
  ),
  presetExercise(
    'Leg Swings',
    'hamstrings,hip flexors',
    'none',
    'stretching',
    'Hold a wall for balance and swing one leg forward and back with control. Switch legs.',
    role: 'warmup',
  ),
  presetExercise(
    'Hip Circles',
    'hips',
    'none',
    'stretching',
    'Hands on hips, draw wide slow circles with your pelvis. Reverse direction.',
    role: 'warmup',
  ),
  presetExercise(
    'Inchworm',
    'hamstrings,core,shoulders',
    'none',
    'stretching',
    'Fold forward, walk hands out to a plank, then walk feet back to hands and stand.',
    role: 'warmup',
  ),
  presetExercise(
    'Cat-Cow',
    'back,core',
    'yoga mat',
    'stretching',
    'On hands and knees, alternate arching and rounding the spine with your breath.',
    role: 'warmup',
  ),
  presetExercise(
    'World\'s Greatest Stretch',
    'hips,hamstrings,thoracic spine',
    'none',
    'stretching',
    'Lunge forward, place both hands inside the front foot, rotate one arm to the ceiling. Switch sides.',
    role: 'warmup',
    tier: 'intermediate',
  ),
];
