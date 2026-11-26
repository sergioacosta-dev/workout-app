import '../../domain/coaching.dart';

const strengthDumbbellCoaching = <String, Coaching>{
  'Dumbbell Bench Press': Coaching(
    setup: [
      'Lie on a flat bench with your feet flat on the floor.',
      'Hold a dumbbell in each hand just outside your chest, wrists straight.',
      'Pull your shoulder blades back and down into the bench.',
    ],
    steps: [
      'Press both dumbbells up until your arms are straight.',
      'Pause without banging the weights together.',
      'Lower them slowly until your elbows are about level with the bench.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you press.',
    cues: ['Wrists stacked over elbows', 'Shoulder blades down'],
    mistakes: [
      CoachingMistake(
        mistake: 'Elbows flare straight out to the sides.',
        question: 'Did your elbows stay angled slightly toward your ribs?',
        fix:
            'Bring your elbows in so your upper arms angle down from your shoulders.',
      ),
      CoachingMistake(
        mistake: 'Wrists bend backward.',
        question: 'Did your wrists stay straight over your elbows?',
        fix:
            'Hold the handle low in your palm with your knuckles toward the ceiling.',
      ),
      CoachingMistake(
        mistake: 'Hips lift off the bench.',
        question: 'Did your hips stay on the bench?',
        fix: 'Keep your feet planted and use a lighter weight.',
      ),
    ],
    startsWithLift: true,
  ),
  'Dumbbell Row': Coaching(
    setup: [
      'Put one hand on a bench, chair or your thigh for support.',
      'Hinge at your hips until your chest faces the floor, back flat.',
      'Let the dumbbell hang straight below your shoulder.',
    ],
    steps: [
      'Pull the dumbbell toward your hip, leading with your elbow.',
      'Pause with your elbow close to your side.',
      'Lower slowly until your arm is straight again.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as you lower.',
    cues: ['Elbow to hip', 'Flat back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat the whole time?',
        fix:
            'Push your hips back, bend your knees a little and look at the floor just ahead.',
      ),
      CoachingMistake(
        mistake: 'The chest twists open to lift the weight.',
        question: 'Did your chest stay facing the floor?',
        fix: 'Use a lighter weight and move only your arm and shoulder blade.',
      ),
      CoachingMistake(
        mistake: 'The shoulder shrugs toward the ear.',
        question: 'Did your shoulder stay away from your ear?',
        fix:
            'Start each pull by drawing your shoulder blade toward your back pocket.',
      ),
    ],
    oneSided: true,
    startsWithLift: true,
  ),
};
