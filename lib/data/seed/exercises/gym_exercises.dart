import '../../database.dart';
import '../exercise_seed_helper.dart';

// Gym-equipment presets, spread into the role lists next to this file.

final List<ExercisesTableCompanion> gymStrengthExercises = [
  presetExercise(
    'Barbell Bench Press',
    'chest,triceps',
    'barbell+bench+squat rack',
    'weightlifting',
    'On a bench inside a rack, lower the bar to your mid-chest with control, then press it up. Set the safety bars first, or use a spotter.',
    role: 'strength',
  ),
  presetExercise(
    'Incline Dumbbell Press',
    'chest,shoulders',
    'dumbbells+incline bench',
    'weightlifting',
    'Lie back on an incline bench. Press the dumbbells up over your upper chest, then lower them with control.',
    requiredQty: 2,
    role: 'strength',
  ),
  presetExercise(
    'Cable Triceps Pushdown',
    'triceps',
    'cable machine',
    'weightlifting',
    'With the cable set high, keep your elbows at your sides and push the handle down until your arms are straight. Let it rise slowly.',
    role: 'strength',
  ),
  presetExercise(
    'Lat Pulldown',
    'lats,biceps',
    'lat pulldown machine',
    'weightlifting',
    'Sit with your thighs under the pads. Pull the bar to your upper chest, then let it rise until your arms are straight. Never pull behind your neck.',
    role: 'strength',
  ),
  presetExercise(
    'Leg Press',
    'quads,glutes',
    'leg press',
    'weightlifting',
    'Feet on the platform, lower it until your knees bend about 90 degrees with your hips on the pad, then press up without locking your knees.',
    role: 'strength',
  ),
  presetExercise(
    'Suspension Row',
    'back,biceps',
    'suspension straps',
    'weightlifting',
    'Lean back holding the handles with straight arms and a straight body. Pull your chest toward your hands, then lower with control.',
    role: 'strength',
  ),
  presetExercise(
    'Trap Bar Deadlift',
    'quads,glutes,hamstrings',
    'trap bar',
    'weightlifting',
    'Stand inside the bar, hips back and chest up. Drive through your whole foot to stand tall, then lower with a flat back.',
    role: 'strength',
  ),
];

final List<ExercisesTableCompanion> gymCardioExercises = [
  presetExercise(
    'Treadmill Walk or Jog',
    'legs,cardio',
    'treadmill',
    'cardio',
    'Walk or jog at a steady pace you could still talk at. Clip on the safety key and start slowly.',
    role: 'cardio',
  ),
];

final List<ExercisesTableCompanion> gymCoreExercises = [
  presetExercise(
    'Kneeling Ab Wheel Rollout',
    'core',
    'ab wheel',
    'weightlifting',
    'Kneel on a pad. Roll the wheel forward only as far as your lower back stays still, then pull back.',
    role: 'core',
  ),
];

final List<ExercisesTableCompanion> gymMobilityExercises = [
  presetExercise(
    'Foam Roll Quads',
    'quads',
    'foam roller',
    'stretching',
    'Lie face down with the roller under your thighs. Roll slowly between your hips and just above your knees.',
    role: 'mobility',
    isHold: true,
  ),
];
