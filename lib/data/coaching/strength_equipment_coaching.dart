import '../../domain/coaching.dart';

const strengthEquipmentCoaching = <String, Coaching>{
  'Barbell Squat': Coaching(
    setup: [
      'In a rack, rest the bar on your upper back, not on your neck.',
      'Set the safety bars just below your lowest squat position.',
      'Stand with your feet about shoulder-width apart, toes slightly out.',
    ],
    steps: [
      'Take a breath and tighten your stomach.',
      'Bend your hips and knees to sit down between your heels.',
      'Go as low as you can with a flat back, aiming for thighs parallel.',
      'Drive through your whole foot to stand up.',
    ],
    breathing:
        'Breathe in and brace before lowering. Breathe out as you stand.',
    cues: ['Whole foot on the floor', 'Knees follow toes'],
    mistakes: [
      CoachingMistake(
        mistake: 'Heels lift off the floor.',
        question: 'Did your heels stay down?',
        fix:
            'Widen your stance a little and sit only as low as your heels allow.',
      ),
      CoachingMistake(
        mistake: 'Knees cave inward.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Push your knees outward as you go down and up.',
      ),
      CoachingMistake(
        mistake: 'The lower back rounds at the bottom.',
        question: 'Did your back stay flat all the way down?',
        fix: 'Stop just above the point where your back starts to round.',
      ),
    ],
  ),
};
