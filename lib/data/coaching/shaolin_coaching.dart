import '../../domain/coaching.dart';

/// Stances, strikes and sitting for the Warrior Monk plan.
const Map<String, Coaching> shaolinCoaching = {
  'Horse Stance': Coaching(
    setup: [
      'Stand with your feet about twice shoulder width.',
      'Point your toes forward or slightly out.',
    ],
    steps: [
      'Sit straight down, as low as your knees are happy.',
      'Press your knees out over your feet.',
      'Hold your fists at your hips and your chest upright.',
    ],
    breathing: 'Breathe slowly into your belly. Do not hold your breath.',
    cues: ['Back upright', 'Knees out'],
    mistakes: [
      CoachingMistake(
        mistake: 'The knees cave inward.',
        question: 'Did your knees stay over your feet?',
        fix: 'Narrow your stance a little and push your knees out.',
      ),
      CoachingMistake(
        mistake: 'The torso tips forward.',
        question: 'Did your chest stay upright?',
        fix: 'Stand a little higher and tuck your hips under.',
      ),
    ],
    timerOnly: true,
  ),
  'Bow Stance': Coaching(
    setup: [
      'Stand with your feet hip width apart.',
      'Take a long step forward with one foot.',
    ],
    steps: [
      'Bend the front knee until it sits over the ankle.',
      'Keep the back leg straight and its heel down.',
      'Face your hips and chest forward and hold.',
    ],
    breathing: 'Breathe slowly and evenly.',
    cues: ['Front knee over ankle', 'Back heel down'],
    mistakes: [
      CoachingMistake(
        mistake: 'The front knee drifts past the toes.',
        question: 'Did your front knee stay over your ankle?',
        fix: 'Take a longer step.',
      ),
      CoachingMistake(
        mistake: 'The back heel lifts.',
        question: 'Did your back heel stay on the floor?',
        fix: 'Shorten the step and turn the back foot out slightly.',
      ),
    ],
    oneSided: true,
    timerOnly: true,
  ),
  'Crane Stance': Coaching(
    setup: [
      'Stand tall, near a wall if your balance is new.',
      'Shift your weight onto one foot.',
    ],
    steps: [
      'Lift the other knee to hip height.',
      'Open your arms to the sides.',
      'Look at one still point and hold.',
    ],
    breathing: 'Breathe calmly.',
    cues: ['Eyes on one spot', 'Stand tall'],
    mistakes: [
      CoachingMistake(
        mistake: 'The standing hip sticks out.',
        question: 'Did your hips stay level?',
        fix: 'Lower the lifted knee a little.',
      ),
      CoachingMistake(
        mistake: 'The standing knee locks.',
        question: 'Did your standing knee stay soft?',
        fix: 'Unlock it with a slight bend.',
      ),
    ],
    oneSided: true,
    timerOnly: true,
  ),
  'Horse Stance Punch': Coaching(
    setup: [
      'Take a horse stance at a height you can keep.',
      'Hold both fists at your hips, palms up.',
    ],
    steps: [
      'Punch straight ahead, turning the palm down.',
      'Pull that fist back as the other one goes out.',
      'Keep your hips still and your back upright.',
    ],
    breathing: 'Breathe out sharply with each punch.',
    cues: ['Hips still', 'Pull the other fist back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The elbow snaps straight.',
        question: 'Did your elbow stay slightly soft?',
        fix: 'Stop the punch just short of locking.',
      ),
      CoachingMistake(
        mistake: 'The body sways with each punch.',
        question: 'Did your hips stay still?',
        fix: 'Punch a little slower.',
      ),
    ],
    timerOnly: true,
  ),
  'Front Kick': Coaching(
    setup: [
      'Stand with one foot slightly back and hands up.',
      'Hold a wall if you need balance.',
    ],
    steps: [
      'Lift the knee of the kicking leg.',
      'Extend the foot forward at a low height.',
      'Pull it back, then set it down under control.',
    ],
    breathing: 'Breathe out as the foot goes out.',
    cues: ['Knee first', 'Keep it low'],
    mistakes: [
      CoachingMistake(
        mistake: 'The leg swings up straight.',
        question: 'Did you lift your knee before extending?',
        fix: 'Pause with the knee up, then kick.',
      ),
      CoachingMistake(
        mistake: 'The knee locks at the end.',
        question: 'Did your knee stay slightly bent?',
        fix: 'Kick with less force and stop short.',
      ),
    ],
    oneSided: true,
    timerOnly: true,
  ),
  'Side Kick': Coaching(
    setup: [
      'Stand side on to where you are kicking.',
      'Hold a wall if you need balance.',
    ],
    steps: [
      'Lift the knee of the near leg across your body.',
      'Push the heel out to the side.',
      'Bring the knee back before setting the foot down.',
    ],
    breathing: 'Breathe out as you push the heel out.',
    cues: ['Lead with the heel', 'Height you control'],
    mistakes: [
      CoachingMistake(
        mistake: 'The kick goes too high and you lean far over.',
        question: 'Did you stay balanced through the whole kick?',
        fix: 'Kick lower.',
      ),
      CoachingMistake(
        mistake: 'The toes point up.',
        question: 'Did your heel lead the kick?',
        fix: 'Turn your toes slightly down.',
      ),
    ],
    oneSided: true,
    timerOnly: true,
  ),
  'Seated Breathing': Coaching(
    setup: [
      'Sit on the floor, a cushion or a chair.',
      'Rest your hands on your legs.',
    ],
    steps: [
      'Lengthen your back and drop your shoulders.',
      'Breathe in through your nose into your belly.',
      'Breathe out slowly, longer than the breath in.',
    ],
    breathing: 'Slow and comfortable, never straining.',
    cues: ['Long exhale', 'Soft shoulders'],
    mistakes: [
      CoachingMistake(
        mistake: 'The shoulders rise with each breath.',
        question: 'Did your shoulders stay relaxed?',
        fix: 'Let your belly move instead.',
      ),
      CoachingMistake(
        mistake: 'The breath is forced.',
        question: 'Did breathing feel easy?',
        fix: 'Breathe at your own pace.',
      ),
    ],
    timerOnly: true,
  ),
  'Seated Stillness': Coaching(
    setup: [
      'Sit comfortably with your back tall.',
      'Close your eyes or look softly at the floor.',
    ],
    steps: [
      'Let your breath happen on its own.',
      'Notice when your mind wanders.',
      'Come back to your breath without fuss.',
    ],
    breathing: 'Natural breathing.',
    cues: ['Stay still', 'Return to the breath'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back slumps.',
        question: 'Did you stay sitting tall?',
        fix: 'Sit against a wall.',
      ),
      CoachingMistake(
        mistake: 'A sore leg gets ignored.',
        question: 'Were you comfortable enough to stay?',
        fix: 'Move to a chair or cushion.',
      ),
    ],
    timerOnly: true,
  ),
};
