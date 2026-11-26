import '../../domain/coaching.dart';

const cardioCoaching = <String, Coaching>{
  'High Knees': Coaching(
    setup: [
      'Stand tall with your feet hip-width apart in a clear space.',
      'Bend your arms at your sides, ready to pump.',
    ],
    steps: [
      'Run in place, lifting one knee at a time toward hip height.',
      'Swing the opposite arm forward with each knee.',
      'Land softly on the balls of your feet.',
    ],
    breathing: 'Breathe in a steady rhythm. Slow down if you cannot.',
    cues: ['Stay tall', 'Land softly'],
    mistakes: [
      CoachingMistake(
        mistake: 'You lean back to lift the knees.',
        question: 'Did your chest stay over your hips?',
        fix: 'Lift your knees a little lower and stay upright.',
      ),
      CoachingMistake(
        mistake: 'Landings are loud and heavy.',
        question: 'Did you land quietly?',
        fix: 'Slow down and bend your knees slightly as you land.',
      ),
      CoachingMistake(
        mistake: 'The arms stop moving.',
        question: 'Did your arms keep pumping?',
        fix: 'Slow the pace until your arms and legs move together.',
      ),
    ],
  ),
};
