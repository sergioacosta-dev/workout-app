import '../../domain/coaching.dart';

const gymDumbbellCoaching = <String, Coaching>{
  'EZ Bar Curl': Coaching(
    rep: 'curl the bar up and lower it.',
    setup: [
      'Stand tall with your feet hip-width apart.',
      'Hold the angled parts of the bar with your palms facing up, arms straight.',
    ],
    steps: [
      'Keep your elbows by your sides.',
      'Curl the bar up toward your shoulders.',
      'Pause briefly.',
      'Lower it slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you curl. Breathe in as you lower.',
    cues: ['Elbows stay put', 'Lower slowly'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The body swings to lift the bar.',
        question: 'Did your upper body stay still?',
        fix: 'Use less weight and keep your stomach tight.',
      ),
      CoachingMistake(
        mistake: 'The elbows drift forward.',
        question: 'Did your elbows stay by your sides?',
        fix: 'Keep your upper arms still and move only your forearms.',
      ),
    ],
  ),
  'EZ Bar Lying Triceps Extension': Coaching(
    rep: 'lower the bar behind your head and straighten your arms.',
    setup: [
      'Start light. The bar passes close to your head.',
      'Sit on the end of the bench holding the inner angled grips, with the bar on your thighs.',
      'Bring the bar to your chest, lie back with your feet flat, and press it up until your arms are straight.',
    ],
    steps: [
      'Tilt your straight arms back a little.',
      'Bend only your elbows and lower the bar just behind the top of your head.',
      'Straighten your arms to the start.',
      'After the last rep, lower the bar to your chest and sit up, resting it on your thighs.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you straighten.',
    cues: ['Upper arms stay still', 'Control the bar'],
    mistakes: [
      CoachingMistake(
        mistake: 'The elbows spread wide.',
        question: 'Did your elbows stay about shoulder-width apart?',
        fix: 'Use less weight and keep your elbows pointing up.',
      ),
      CoachingMistake(
        mistake: 'The bar drops quickly toward the head.',
        question: 'Did you control the bar the whole way down?',
        fix: 'Use a lighter weight, or ask for a spotter.',
      ),
    ],
  ),
  'EZ Bar Preacher Curl': Coaching(
    rep: 'curl the bar up and lower it.',
    setup: [
      'Set the seat so the top of the pad sits under your armpits.',
      'Rest your upper arms flat on the pad.',
      'Hold the angled grips with your palms up and elbows slightly bent.',
    ],
    steps: [
      'Curl the bar up until your forearms are nearly upright.',
      'Pause briefly.',
      'Lower it slowly, stopping just short of straight arms.',
    ],
    breathing: 'Breathe out as you curl. Breathe in as you lower.',
    cues: ['Arms stay on the pad', 'Slow on the way down'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The arms snap straight at the bottom.',
        question: 'Did you keep a slight bend at the bottom?',
        fix: 'Use less weight and stop a little earlier.',
      ),
      CoachingMistake(
        mistake: 'The hips lift off the seat to heave the bar.',
        question: 'Did you stay seated the whole time?',
        fix: 'Choose a lighter weight.',
      ),
    ],
  ),
  'Dumbbell Preacher Curl': Coaching(
    rep: 'curl the weight up and lower it.',
    setup: [
      'Set the seat so the top of the pad sits under your armpit.',
      'Rest one upper arm flat on the pad, palm up, elbow slightly bent.',
    ],
    steps: [
      'Curl the dumbbell toward your shoulder.',
      'Pause briefly.',
      'Lower it slowly, stopping just short of a straight arm.',
    ],
    breathing: 'Breathe out as you curl. Breathe in as you lower.',
    cues: ['Arm stays on the pad', 'Slow on the way down'],
    startsWithLift: true,
    oneSided: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The arm snaps straight at the bottom.',
        question: 'Did you keep a slight bend at the bottom?',
        fix: 'Use less weight and stop a little earlier.',
      ),
      CoachingMistake(
        mistake: 'The wrist curls in to help.',
        question: 'Did your wrist stay straight?',
        fix:
            'Lighten the weight and keep your knuckles in line with your forearm.',
      ),
    ],
  ),
  'Incline Dumbbell Curl': Coaching(
    rep: 'curl both weights up and lower them.',
    setup: [
      'Set the bench to about 45 to 60 degrees.',
      'Sit back with your head and shoulders on the pad.',
      'Let your arms hang straight down, palms forward.',
    ],
    steps: [
      'Curl both weights toward your shoulders.',
      'Pause briefly.',
      'Lower them slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you curl. Breathe in as you lower.',
    cues: ['Elbows point down', 'Back stays on the pad'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The elbows swing forward.',
        question: 'Did your upper arms stay hanging down?',
        fix: 'Use lighter weights.',
      ),
      CoachingMistake(
        mistake: 'The shoulders roll off the pad.',
        question: 'Did your shoulders stay on the bench?',
        fix: 'Draw your shoulders back before each curl.',
      ),
    ],
  ),
  'Chest-Supported Dumbbell Row': Coaching(
    rep: 'row both weights up and lower them.',
    setup: [
      'Set the bench to a low incline.',
      'Lie chest down with your feet braced on the floor.',
      'Let your arms hang straight with a weight in each hand.',
    ],
    steps: [
      'Pull your elbows back toward your hips.',
      'Squeeze your shoulder blades together.',
      'Lower slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you row. Breathe in as you lower.',
    cues: ['Chest stays on the pad', 'Elbows to hips'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The chest lifts off the bench.',
        question: 'Did your chest stay on the pad?',
        fix: 'Use lighter weights.',
      ),
      CoachingMistake(
        mistake: 'The shoulders shrug toward the ears.',
        question: 'Did your shoulders stay down?',
        fix: 'Draw your shoulders down before you pull.',
      ),
    ],
  ),
  'Seated Dumbbell Shoulder Press': Coaching(
    rep: 'press both weights overhead and lower them to your shoulders.',
    setup: [
      'Sit near the end of the bench, or upright against a back pad.',
      'Rest the weights on your thighs, then bring them to shoulder height one at a time.',
      'Plant your feet and tighten your stomach.',
    ],
    steps: [
      'Press both weights up until your arms are straight.',
      'Pause without arching your back.',
      'Lower them slowly to shoulder height.',
    ],
    breathing: 'Breathe out as you press. Breathe in as you lower.',
    cues: ['Ribs down', 'Wrists over elbows'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your ribs stay down?',
        fix: 'Use lighter weights and tighten your stomach.',
      ),
      CoachingMistake(
        mistake: 'The weights drop low behind the shoulders.',
        question: 'Did your shoulders feel comfortable at the bottom?',
        fix: 'Stop at about ear height with your elbows slightly forward.',
      ),
    ],
  ),
  'Dumbbell Hip Thrust': Coaching(
    rep: 'lift your hips and lower them.',
    setup: [
      'Make sure the bench cannot slide.',
      'Sit on the floor with your upper back against the side of the bench.',
      'Hold one dumbbell across your hips, knees bent and feet flat.',
    ],
    steps: [
      'Press through your whole foot and lift your hips.',
      'Stop when your body is level from shoulders to knees.',
      'Squeeze your glutes for a moment.',
      'Lower your hips with control.',
    ],
    breathing: 'Breathe out as you lift. Breathe in as you lower.',
    cues: ['Chin tucked', 'Squeeze at the top'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches at the top.',
        question: 'Did you finish with your hips level and no arch?',
        fix: 'Stop earlier and tuck your hips under.',
      ),
      CoachingMistake(
        mistake: 'The feet are too close or too far.',
        question: 'Were your shins about upright at the top?',
        fix: 'Move your feet until your knees bend about 90 degrees.',
      ),
    ],
  ),
  'Kettlebell Goblet Squat': Coaching(
    rep: 'squat down and stand back up.',
    setup: [
      'Hold the sides of the handle with the bell against your chest.',
      'Stand with your feet about shoulder-width apart, toes slightly out.',
    ],
    steps: [
      'Sit down between your knees.',
      'Go as low as you can with your heels down and back flat.',
      'Press through your whole foot to stand.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you stand.',
    cues: ['Chest up', 'Knees follow toes'],
    mistakes: [
      CoachingMistake(
        mistake: 'The heels lift.',
        question: 'Did your heels stay down?',
        fix: 'Do not go as low, or widen your stance.',
      ),
      CoachingMistake(
        mistake: 'The knees cave inward.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Push your knees out as you stand.',
      ),
    ],
  ),
  'Trap Bar Shrug': Coaching(
    rep: 'shrug your shoulders up and lower them.',
    setup: [
      'Stand inside the bar with your feet hip-width apart.',
      'Pick it up with a flat back by bending your hips and knees.',
      'Stand tall with straight arms.',
    ],
    steps: [
      'Lift your shoulders straight up.',
      'Pause briefly.',
      'Lower them slowly.',
    ],
    breathing: 'Breathe out as you lift. Breathe in as you lower.',
    cues: ['Arms stay straight', 'Straight up and down'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The shoulders roll in circles.',
        question: 'Did your shoulders move straight up and down?',
        fix: 'Skip the roll and lift straight.',
      ),
      CoachingMistake(
        mistake: 'The elbows bend to pull the bar.',
        question: 'Did your arms stay straight?',
        fix: 'Use less weight.',
      ),
    ],
  ),
};
