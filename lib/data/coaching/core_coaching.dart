import '../../domain/coaching.dart';

const coreCoaching = <String, Coaching>{
  'Crunch': Coaching(
    setup: [
      'Lie on your back with your knees bent and feet flat.',
      'Rest your fingertips beside your head or cross your arms on your chest.',
    ],
    steps: [
      'Curl your head and shoulders off the floor.',
      'Pause while your lower back stays down.',
      'Lower slowly to the floor.',
    ],
    breathing: 'Breathe out as you curl up. Breathe in as you lower.',
    cues: ['Ribs toward hips', 'Neck relaxed'],
    mistakes: [
      CoachingMistake(
        mistake: 'Hands pull the head forward.',
        question: 'Did your neck stay relaxed?',
        fix:
            'Keep a fist-sized gap under your chin or cross your arms on your chest.',
      ),
      CoachingMistake(
        mistake: 'You sit all the way up.',
        question: 'Did your lower back stay on the floor?',
        fix: 'Lift only until your shoulder blades leave the floor.',
      ),
      CoachingMistake(
        mistake: 'You drop back down fast.',
        question: 'Did you lower with control?',
        fix: 'Count three seconds on the way down.',
      ),
    ],
    startsWithLift: true,
  ),
  'Plank': Coaching(
    setup: [
      'Place your forearms on the floor with elbows under your shoulders.',
      'Step back onto your toes with your feet about hip-width apart.',
    ],
    steps: [
      'Lift until your body is straight from head to heels.',
      'Tighten your stomach and glutes.',
      'Hold still. End the hold when you can no longer stay straight.',
    ],
    breathing: 'Take slow, steady breaths. Do not hold your breath.',
    cues: ['Squeeze glutes', 'One straight line'],
    mistakes: [
      CoachingMistake(
        mistake: 'Hips sag.',
        question: 'Did your hips stay up in line?',
        fix: 'Squeeze your glutes. Drop to your knees if you still sag.',
      ),
      CoachingMistake(
        mistake: 'Hips rise high.',
        question: 'Did your hips stay level with your shoulders?',
        fix: 'Lower your hips until your body forms a straight line.',
      ),
      CoachingMistake(
        mistake: 'The shoulders collapse.',
        question: 'Did you keep pushing the floor away?',
        fix: 'Press through your forearms to keep your upper back firm.',
      ),
    ],
  ),
};
