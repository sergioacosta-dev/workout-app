import '../../domain/coaching.dart';

const strengthBodyweightCoaching = <String, Coaching>{
  'Push-Up': Coaching(
    setup: [
      'Place your hands on the floor a little wider than your shoulders.',
      'Step your feet back so your body is straight from head to heels.',
      'Tighten your stomach and glutes.',
    ],
    steps: [
      'Bend your elbows and lower your chest toward the floor.',
      'Stop just above the floor, or as low as you can stay straight.',
      'Push the floor away until your arms are straight.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you push.',
    cues: ['One straight line', 'Elbows angled back'],
    mistakes: [
      CoachingMistake(
        mistake: 'Hips sag or stick up.',
        question: 'Did your body stay in a straight line?',
        fix:
            'Squeeze your glutes and stomach. If you cannot hold the line, do them on your knees.',
      ),
      CoachingMistake(
        mistake: 'Elbows flare straight out.',
        question: 'Did your elbows point back at an angle?',
        fix:
            'Turn the creases of your elbows forward and keep your elbows nearer your ribs.',
      ),
      CoachingMistake(
        mistake: 'The head drops toward the floor.',
        question: 'Did your head stay in line with your back?',
        fix: 'Look at the floor slightly ahead of your hands.',
      ),
    ],
  ),
  'Wall Sit': Coaching(
    setup: [
      'Stand with your back flat against a sturdy wall.',
      'Walk your feet forward about two steps, hip-width apart.',
    ],
    steps: [
      'Slide down toward a position with your thighs parallel to the floor.',
      'Stop higher if you cannot get there comfortably.',
      'Hold still, then push through your feet to slide back up.',
    ],
    breathing: 'Breathe slowly and steadily. Do not hold your breath.',
    cues: ['Knees over ankles', 'Weight in your heels'],
    mistakes: [
      CoachingMistake(
        mistake: 'Knees drift past the toes.',
        question: 'Did your knees stay above your ankles?',
        fix: 'Move your feet farther from the wall.',
      ),
      CoachingMistake(
        mistake: 'Knees fall inward.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Press your knees gently outward.',
      ),
      CoachingMistake(
        mistake: 'Hands push on the thighs.',
        question: 'Did you hold it without pushing on your legs?',
        fix:
            'Let your arms hang or rest them against the wall, and sit a little higher.',
      ),
    ],
  ),
};
