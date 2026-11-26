import '../../domain/coaching.dart';

const stretchUpperCoaching = <String, Coaching>{
  'Wrist Flexor Stretch': Coaching(
    setup: ['Sit or stand tall.', 'Reach one arm forward with your palm up.'],
    steps: [
      'Let your wrist bend so your fingers point down.',
      'With your other hand, draw the fingers back gently.',
      'Hold at a mild stretch.',
    ],
    breathing: 'Breathe slowly.',
    cues: ['Gentle pull', 'Shoulders relaxed'],
    mistakes: [
      CoachingMistake(
        mistake: 'The fingers are pulled hard.',
        question: 'Did the stretch stay gentle?',
        fix: 'Ease off until it feels mild.',
      ),
      CoachingMistake(
        mistake: 'You feel tingling or numbness.',
        question: 'Was your hand free of tingling or numbness?',
        fix: 'Let go. If it continues, ask a qualified person.',
      ),
    ],
    oneSided: true,
  ),
  'Wrist Extensor Stretch': Coaching(
    setup: ['Sit or stand tall.', 'Reach one arm forward with your palm down.'],
    steps: [
      'Let your hand drop.',
      'With your other hand, draw it gently down and toward you.',
      'Hold at a mild stretch.',
    ],
    breathing: 'Breathe slowly.',
    cues: ['Gentle pull', 'Soft elbow'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hand is pulled hard.',
        question: 'Did the stretch stay gentle?',
        fix: 'Ease off until it feels mild.',
      ),
      CoachingMistake(
        mistake: 'The shoulder tenses up.',
        question: 'Did your shoulder stay relaxed?',
        fix: 'Lower your arm a little.',
      ),
    ],
    oneSided: true,
  ),
  'Cross-Body Shoulder Stretch': Coaching(
    setup: [
      'Sit or stand tall with your shoulders relaxed.',
      'Bring one arm across your chest.',
    ],
    steps: [
      'Hold it above or below the elbow with your other arm.',
      'Draw it gently closer.',
      'Hold still.',
    ],
    breathing: 'Breathe slowly.',
    cues: ['Shoulder down', 'Chest forward'],
    mistakes: [
      CoachingMistake(
        mistake: 'The shoulder hunches up.',
        question: 'Did your shoulder stay down?',
        fix: 'Lower the arm slightly and pull less.',
      ),
      CoachingMistake(
        mistake: 'The body twists with the arm.',
        question: 'Did your chest stay facing forward?',
        fix: 'Pull less and keep your hips and chest still.',
      ),
    ],
    oneSided: true,
  ),
  'Overhead Triceps Stretch': Coaching(
    setup: ['Sit or stand tall.', 'Reach one arm toward the ceiling.'],
    steps: [
      'Bend that elbow so your hand drops behind your upper back.',
      'Hold the elbow with your other hand and guide it gently.',
      'Hold still.',
    ],
    breathing: 'Breathe slowly.',
    cues: ['Ribs down', 'Gentle guide'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your ribs stay down?',
        fix: 'Tighten your stomach and pull less.',
      ),
      CoachingMistake(
        mistake: 'The head is pushed forward.',
        question: 'Did your neck stay relaxed and upright?',
        fix: 'Ease the arm back a little.',
      ),
    ],
    oneSided: true,
  ),
  'Doorway Chest Stretch': Coaching(
    setup: [
      'Stand in a solid, open doorway with the door held out of the way.',
      'Place your forearms on the frame with elbows at or just below shoulder height.',
    ],
    steps: [
      'Step one foot forward through the doorway.',
      'Shift gently until you feel a stretch across your chest.',
      'Hold still.',
    ],
    breathing: 'Breathe deeply into your chest.',
    cues: ['Ribs down', 'Gentle lean'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your ribs stay down?',
        fix: 'Tighten your stomach and lean less.',
      ),
      CoachingMistake(
        mistake: 'The front of the shoulder pinches.',
        question: 'Did your shoulders feel comfortable?',
        fix: 'Lower your elbows and ease back. Stop if it hurts.',
      ),
    ],
  ),
  'Wall Biceps Stretch': Coaching(
    setup: [
      'Stand side-on to a wall.',
      'Place your palm on it behind you, at or below shoulder height, with a soft elbow.',
    ],
    steps: [
      'Turn your body slowly away from that arm.',
      'Stop at a gentle stretch in your arm and chest.',
      'Hold still.',
    ],
    breathing: 'Breathe slowly.',
    cues: ['Turn slowly', 'Soft elbow'],
    mistakes: [
      CoachingMistake(
        mistake: 'The shoulder is forced back.',
        question: 'Did your shoulder feel comfortable?',
        fix: 'Turn less and lower your hand. Stop if it hurts.',
      ),
      CoachingMistake(
        mistake: 'The elbow locks hard.',
        question: 'Did your elbow stay slightly soft?',
        fix: 'Bend it a little.',
      ),
    ],
    oneSided: true,
  ),
  'Side-Reach Lat Stretch': Coaching(
    setup: [
      'Stand with your feet about hip-width apart, knees soft.',
      'Raise one arm overhead.',
    ],
    steps: [
      'Lengthen up through that arm.',
      'Lean gently to the opposite side.',
      'Hold where you feel a mild stretch down your side.',
    ],
    breathing: 'Breathe slowly into your ribs.',
    cues: ['Reach long', 'Hips quiet'],
    mistakes: [
      CoachingMistake(
        mistake: 'The chest tips forward or twists.',
        question: 'Did you lean straight to the side?',
        fix: 'Lean less far and face forward.',
      ),
      CoachingMistake(
        mistake: 'The shoulder jams up to the ear.',
        question: 'Did your shoulder feel comfortable?',
        fix: 'Lower your arm or rest your hand behind your head.',
      ),
    ],
    oneSided: true,
  ),
  'Knees-to-Chest Stretch': Coaching(
    setup: [
      'Lie on your back on a comfortable surface.',
      'Bend your knees with your feet flat.',
    ],
    steps: [
      'Draw both knees toward your chest.',
      'Hold behind your thighs or around your shins.',
      'Rest there without rocking hard.',
    ],
    breathing: 'Breathe slowly and relax your back.',
    cues: ['Head resting', 'Gentle hold'],
    mistakes: [
      CoachingMistake(
        mistake: 'The head and shoulders lift.',
        question: 'Did your head and shoulders stay down?',
        fix: 'Hold behind your thighs and pull less.',
      ),
      CoachingMistake(
        mistake: 'Your back or knees hurt.',
        question: 'Did your back and knees feel comfortable?',
        fix: 'Lower one foot to the floor. Stop if it hurts.',
      ),
    ],
  ),
  'Wall Ankle Stretch': Coaching(
    setup: [
      'Face a wall with your hands on it.',
      'Place one foot a short distance from the wall and the other behind you.',
    ],
    steps: [
      'Bend your front knee toward the wall.',
      'Stop before your front heel lifts.',
      'Hold still.',
    ],
    breathing: 'Breathe slowly.',
    cues: ['Heel down', 'Knee over toes'],
    mistakes: [
      CoachingMistake(
        mistake: 'The heel lifts.',
        question: 'Did your front heel stay down?',
        fix: 'Move your foot closer to the wall.',
      ),
      CoachingMistake(
        mistake: 'The knee falls inward.',
        question: 'Did your knee stay in line with your toes?',
        fix: 'Aim your knee over your middle toes.',
      ),
    ],
    oneSided: true,
  ),
  'Side Lunge Inner Thigh Stretch': Coaching(
    setup: [
      'Take a wide stance with your toes pointing mostly forward.',
      'Hold a chair or wall in front of you if you like.',
    ],
    steps: [
      'Bend one knee and shift your hips toward that side.',
      'Keep the other leg straight until its inner thigh stretches gently.',
      'Hold still.',
    ],
    breathing: 'Breathe slowly.',
    cues: ['Mild stretch only', 'Chest up'],
    mistakes: [
      CoachingMistake(
        mistake: 'You bounce or drop deep.',
        question: 'Did you ease in and hold still?',
        fix: 'Stay higher.',
      ),
      CoachingMistake(
        mistake: 'The bent knee caves inward.',
        question: 'Did your bent knee stay in line with your toes?',
        fix: 'Turn that foot out a little and bend less.',
      ),
    ],
    oneSided: true,
  ),
};
