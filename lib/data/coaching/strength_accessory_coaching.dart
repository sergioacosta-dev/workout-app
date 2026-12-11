import '../../domain/coaching.dart';

const strengthAccessoryCoaching = <String, Coaching>{
  'Dumbbell Hammer Curl': Coaching(
    rep: 'curl up and lower back down.',
    setup: [
      'Stand tall with a dumbbell in each hand, arms straight.',
      'Turn your palms to face each other, elbows by your sides.',
    ],
    steps: [
      'Curl the dumbbells toward your shoulders with palms still facing in.',
      'Pause with your elbows by your sides.',
      'Lower slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you curl. Breathe in as you lower.',
    cues: ['Thumbs up', 'Elbows stay put'],
    mistakes: [
      CoachingMistake(
        mistake: 'The body swings.',
        question: 'Did your body stay still?',
        fix: 'Use a lighter weight and stand tall.',
      ),
      CoachingMistake(
        mistake: 'The elbows drift forward.',
        question: 'Did your elbows stay by your sides?',
        fix: 'Stop the curl a little lower.',
      ),
    ],
    startsWithLift: true,
  ),
  'Dumbbell Reverse Fly': Coaching(
    rep: 'raise your arms and lower them.',
    setup: [
      'Hold a light dumbbell in each hand and soften your knees.',
      'Hinge forward with a flat back and let your arms hang with elbows slightly bent.',
    ],
    steps: [
      'Raise your arms out to the sides, up to about shoulder height.',
      'Squeeze your shoulder blades briefly.',
      'Lower slowly.',
    ],
    breathing: 'Breathe out as you raise. Breathe in as you lower.',
    cues: ['Flat back', 'Lead with elbows'],
    mistakes: [
      CoachingMistake(
        mistake: 'The chest bounces up to swing the weights.',
        question: 'Did your chest stay at the same angle?',
        fix: 'Use a lighter weight.',
      ),
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat?',
        fix: 'Hinge a little higher and bend your knees more.',
      ),
      CoachingMistake(
        mistake: 'The shoulders shrug.',
        question: 'Did your shoulders stay away from your ears?',
        fix: 'Raise your arms a little less high.',
      ),
    ],
    startsWithLift: true,
  ),
  'Dumbbell Shrug': Coaching(
    rep: 'shrug up and lower your shoulders.',
    setup: [
      'Stand tall with a dumbbell in each hand at your sides.',
      'Relax your shoulders and keep your arms straight.',
    ],
    steps: [
      'Lift your shoulders straight up toward your ears.',
      'Pause.',
      'Lower them slowly all the way.',
    ],
    breathing: 'Breathe out as you lift. Breathe in as you lower.',
    cues: ['Straight up and down', 'Arms relaxed'],
    mistakes: [
      CoachingMistake(
        mistake: 'The shoulders roll in circles.',
        question: 'Did your shoulders move straight up and down?',
        fix: 'Skip the roll and lift straight.',
      ),
      CoachingMistake(
        mistake: 'The head pokes forward.',
        question: 'Did your head stay over your shoulders?',
        fix: 'Look ahead with your chin gently back.',
      ),
    ],
    startsWithLift: true,
  ),
  'Dumbbell Floor Fly': Coaching(
    rep: 'open your arms out and bring them back together.',
    setup: [
      'Lie on the floor with your knees bent and feet flat.',
      'Hold a light dumbbell in each hand above your chest, palms facing, elbows slightly bent.',
    ],
    steps: [
      'Open your arms out to the sides in a wide arc.',
      'Stop when your upper arms touch the floor gently.',
      'Bring the weights back together above your chest.',
    ],
    breathing: 'Breathe in as you open. Breathe out as you close.',
    cues: ['Soft elbows', 'Touch down gently'],
    mistakes: [
      CoachingMistake(
        mistake: 'The arms drop to the floor.',
        question: 'Did your arms touch down gently?',
        fix: 'Use a lighter weight and slow down.',
      ),
      CoachingMistake(
        mistake: 'The elbows bend and straighten a lot.',
        question: 'Did your elbow bend stay the same?',
        fix: 'Hold a soft bend and move from your shoulders.',
      ),
      CoachingMistake(
        mistake: 'The front of the shoulder hurts.',
        question: 'Did your shoulders feel comfortable?',
        fix: 'Stop before the floor, or stop the exercise if it hurts.',
      ),
    ],
  ),
  'Dumbbell Triceps Kickback': Coaching(
    rep: 'straighten your elbow, then bend it back.',
    setup: [
      'Rest one hand on a bench, chair or your thigh and hinge forward with a flat back.',
      'Hold a dumbbell with your upper arm by your side and elbow bent.',
    ],
    steps: [
      'Straighten your elbow to move the weight back.',
      'Pause with your arm straight.',
      'Bend your elbow slowly to the start.',
    ],
    breathing: 'Breathe out as you straighten. Breathe in as you bend.',
    cues: ['Upper arm still', 'Flat back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The whole arm swings.',
        question: 'Did your upper arm stay still by your side?',
        fix: 'Use a lighter weight and move only at the elbow.',
      ),
      CoachingMistake(
        mistake: 'The chest twists open.',
        question: 'Did your chest stay facing the floor?',
        fix: 'Support yourself with your free hand.',
      ),
    ],
    oneSided: true,
    startsWithLift: true,
  ),
  'Dumbbell Thruster': Coaching(
    rep: 'squat, stand, press overhead, and return the weight to the start.',
    setup: [
      'Practice a goblet squat and an overhead press first.',
      'Stand with feet shoulder-width apart, a dumbbell at each shoulder.',
    ],
    steps: [
      'Squat down with your chest up and heels on the floor.',
      'Drive up to stand.',
      'Press the dumbbells overhead as you finish.',
      'Bring them to your shoulders before the next squat.',
    ],
    breathing:
        'Breathe in as you squat. Breathe out as you drive up and press.',
    cues: ['Heels down', 'Ribs down overhead'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches at the top.',
        question: 'Did your ribs stay down?',
        fix: 'Squeeze your glutes and use lighter weights.',
      ),
      CoachingMistake(
        mistake: 'The knees cave inward.',
        question: 'Did your knees follow your toes?',
        fix: 'Push your knees outward and squat less deep.',
      ),
      CoachingMistake(
        mistake: 'The chest drops in the squat.',
        question: 'Did your chest stay up?',
        fix: 'Keep your elbows slightly forward and use less weight.',
      ),
    ],
  ),
  'Dumbbell Calf Raise': Coaching(
    rep: 'rise onto your toes and lower your heels.',
    setup: [
      'Stand tall with a dumbbell in each hand, feet hip-width apart.',
      'Stand where you have clear, level floor.',
    ],
    steps: [
      'Rise onto the balls of your feet.',
      'Pause at the top.',
      'Lower your heels slowly.',
    ],
    breathing: 'Breathe out as you rise. Breathe in as you lower.',
    cues: ['Rise straight up', 'Lower slowly'],
    mistakes: [
      CoachingMistake(
        mistake: 'The ankles roll outward.',
        question: 'Did your weight stay over your big and second toes?',
        fix: 'Press through the ball of your big toe.',
      ),
      CoachingMistake(
        mistake: 'You lose your balance.',
        question: 'Did you stay steady?',
        fix: 'Put down one dumbbell and hold a wall with that hand.',
      ),
    ],
    startsWithLift: true,
  ),
  'Dumbbell Sumo Deadlift': Coaching(
    rep: 'stand up with the weight and lower it back down.',
    setup: [
      'Set one dumbbell upright between your feet, with feet wide and toes turned out.',
      'Hinge and bend your knees to grip the top end with both hands, back flat.',
    ],
    steps: [
      'Push through your feet to stand tall.',
      'Squeeze your glutes without leaning back.',
      'Push your hips back and bend your knees to set it down gently.',
    ],
    breathing: 'Breathe out as you stand. Breathe in as you lower.',
    cues: ['Flat back', 'Knees over toes'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat?',
        fix:
            'Sit your hips a bit lower, or raise the weight on a sturdy block.',
      ),
      CoachingMistake(
        mistake: 'The knees cave inward.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Push your knees outward as you stand.',
      ),
    ],
    startsWithLift: true,
  ),
  'Suitcase Carry': Coaching(
    setup: [
      'Clear a walking path with nothing to trip on.',
      'Squat down with a flat back, pick up one dumbbell and stand tall.',
    ],
    steps: [
      'Walk with short, steady steps, shoulders level.',
      'Halfway through, set the dumbbell down and switch hands.',
      'Stop and set it down before your grip fails.',
    ],
    breathing: 'Breathe steadily. Do not hold your breath.',
    cues: ['Stand tall', 'Do not lean'],
    mistakes: [
      CoachingMistake(
        mistake: 'The body leans to one side.',
        question: 'Did your shoulders stay level?',
        fix: 'Tighten your stomach, or use a lighter weight.',
      ),
      CoachingMistake(
        mistake: 'Only one side gets worked.',
        question: 'Did you carry it in both hands for equal time?',
        fix: 'Switch hands halfway through.',
      ),
      CoachingMistake(
        mistake: 'The back rounds to pick up or set down.',
        question: 'Did your back stay flat?',
        fix: 'Bend your hips and knees to reach the dumbbell.',
      ),
    ],
    startsWithLift: true,
  ),
  'Farmer\'s Carry': Coaching(
    setup: [
      'Clear a walking path with nothing to trip on.',
      'Squat down with a flat back, pick up both dumbbells and stand tall.',
    ],
    steps: [
      'Walk with short, steady steps.',
      'Turn carefully when you run out of room.',
      'Stop and set the weights down before your grip fails.',
    ],
    breathing: 'Breathe steadily. Do not hold your breath.',
    cues: ['Stand tall', 'Firm grip'],
    mistakes: [
      CoachingMistake(
        mistake: 'The body leans or the shoulders slump.',
        question: 'Did you walk tall with level shoulders?',
        fix: 'Use lighter weights.',
      ),
      CoachingMistake(
        mistake: 'The grip starts to fail while walking.',
        question: 'Did you set the weights down while still in control?',
        fix: 'Stop sooner.',
      ),
      CoachingMistake(
        mistake: 'The back rounds to pick up or set down.',
        question: 'Did your back stay flat?',
        fix: 'Bend your hips and knees to reach the floor.',
      ),
    ],
  ),
  'Dumbbell Pullover': Coaching(
    rep: 'reach the weight back overhead and bring it back.',
    setup: [
      'Lie on the floor with your knees bent and feet flat.',
      'Hold one light dumbbell securely with both hands above your chest, elbows slightly bent.',
    ],
    steps: [
      'Reach the weight back overhead in a slow arc.',
      'Stop before your ribs lift or your shoulders complain.',
      'Bring it back above your chest.',
    ],
    breathing: 'Breathe in as you reach back. Breathe out as you return.',
    cues: ['Ribs down', 'Secure grip'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your ribs stay down?',
        fix: 'Reach back less far.',
      ),
      CoachingMistake(
        mistake: 'The weight feels unsteady over your face.',
        question: 'Did you keep a secure grip the whole time?',
        fix: 'Stop, use a lighter weight and cup it firmly with both hands.',
      ),
      CoachingMistake(
        mistake: 'The shoulders pinch.',
        question: 'Did your shoulders feel comfortable?',
        fix: 'Shorten the arc. Stop if it hurts.',
      ),
    ],
  ),
  'Dumbbell Wrist Curl': Coaching(
    rep: 'curl up and lower back down.',
    setup: [
      'Sit and rest your forearm on your thigh, palm up.',
      'Let your hand hang past your knee, holding a light dumbbell, wrist lowered.',
    ],
    steps: ['Curl your wrist up.', 'Pause.', 'Lower it slowly.'],
    breathing: 'Breathe normally.',
    cues: ['Forearm stays down', 'Small, smooth moves'],
    mistakes: [
      CoachingMistake(
        mistake: 'The forearm lifts off the thigh.',
        question: 'Did your forearm stay on your thigh?',
        fix: 'Use a lighter weight.',
      ),
      CoachingMistake(
        mistake: 'The wrist hurts.',
        question: 'Did your wrist feel comfortable?',
        fix: 'Use a smaller range and less weight. Stop if it hurts.',
      ),
    ],
    oneSided: true,
    startsWithLift: true,
  ),
};
