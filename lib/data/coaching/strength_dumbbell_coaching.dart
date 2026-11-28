import '../../domain/coaching.dart';

const strengthDumbbellCoaching = <String, Coaching>{
  'Dumbbell Bench Press': Coaching(
    rep: 'press the weight up and lower it.',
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
    rep: 'pull the weight in and lower it.',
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
  'Overhead Dumbbell Press': Coaching(
    rep: 'press the weight up and lower it.',
    setup: [
      'Stand with your feet hip-width apart.',
      'Hold the dumbbells at shoulder height with your wrists straight.',
    ],
    steps: [
      'Press both dumbbells overhead until your arms are straight.',
      'Pause with the weights over your shoulders.',
      'Lower them slowly to shoulder height.',
    ],
    breathing: 'Breathe out as you press. Breathe in as you lower.',
    cues: ['Ribs down', 'Glutes tight'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your ribs stay down without arching your back?',
        fix: 'Squeeze your glutes and stomach, and use a lighter weight.',
      ),
      CoachingMistake(
        mistake: 'The weights drift forward.',
        question: 'Did the weights finish over your shoulders?',
        fix:
            'Move your head slightly back to let them pass, then press straight up.',
      ),
      CoachingMistake(
        mistake: 'Legs push to start the weight.',
        question: 'Did your legs stay still?',
        fix: 'Use a weight your arms and shoulders can press on their own.',
      ),
    ],
    startsWithLift: true,
  ),
  'Dumbbell Curl': Coaching(
    rep: 'curl up and lower back down.',
    setup: [
      'Stand tall with a dumbbell in each hand, arms straight.',
      'Turn your palms forward and keep your elbows by your sides.',
    ],
    steps: [
      'Bend your elbows to curl the dumbbells toward your shoulders.',
      'Pause without letting your elbows move forward.',
      'Lower slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you curl. Breathe in as you lower.',
    cues: ['Elbows stay put', 'Stand still'],
    mistakes: [
      CoachingMistake(
        mistake: 'The body swings.',
        question: 'Did your body stay still?',
        fix: 'Use a lighter weight or stand with your back against a wall.',
      ),
      CoachingMistake(
        mistake: 'The elbows drift forward.',
        question: 'Did your elbows stay by your sides?',
        fix: 'Stop the curl just before your elbows start to move.',
      ),
      CoachingMistake(
        mistake: 'The weights drop fast.',
        question: 'Did you lower with control?',
        fix: 'Count three seconds on the way down.',
      ),
    ],
    startsWithLift: true,
  ),
  'Romanian Deadlift': Coaching(
    rep: 'hinge forward and stand back up.',
    setup: [
      'Stand tall with the dumbbells in front of your thighs.',
      'Soften your knees and pull your shoulders back.',
    ],
    steps: [
      'Push your hips back and slide the weights down close to your legs.',
      'Stop when your hamstrings feel stretched or your back would round.',
      'Drive your hips forward to stand tall.',
    ],
    breathing: 'Breathe in and brace as you lower. Breathe out as you stand.',
    cues: ['Hips back', 'Weights close to legs'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat?',
        fix: 'Stop higher and push your hips back instead of reaching down.',
      ),
      CoachingMistake(
        mistake: 'It turns into a squat.',
        question: 'Did your knees bend only a little?',
        fix: 'Keep the knee bend small and move your hips backward.',
      ),
      CoachingMistake(
        mistake: 'The weights swing away from the body.',
        question: 'Did the weights stay close to your legs?',
        fix: 'Gently pull your arms toward your legs as you move.',
      ),
    ],
  ),
  'Goblet Squat': Coaching(
    rep: 'squat down and stand back up.',
    setup: [
      'Hold one end of a dumbbell upright against your chest with both hands.',
      'Stand with your feet about shoulder-width apart, toes slightly out.',
    ],
    steps: [
      'Sit down between your heels with your chest up.',
      'Go as low as you can while your heels stay down and your back stays flat.',
      'Push through your whole foot to stand.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you stand.',
    cues: ['Chest up', 'Knees follow toes'],
    mistakes: [
      CoachingMistake(
        mistake: 'Heels lift off the floor.',
        question: 'Did your heels stay down?',
        fix: 'Widen your stance a little and squat less deep.',
      ),
      CoachingMistake(
        mistake: 'Knees cave inward.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Push your knees outward as you go down and up.',
      ),
      CoachingMistake(
        mistake: 'The weight pulls the chest down.',
        question: 'Did your chest stay up?',
        fix: 'Hold the dumbbell closer to your body or use a lighter one.',
      ),
    ],
  ),
  'Dumbbell Lateral Raise': Coaching(
    rep: 'raise your arms and lower them.',
    setup: [
      'Stand tall with a light dumbbell in each hand by your sides.',
      'Bend your elbows slightly and relax your shoulders.',
    ],
    steps: [
      'Raise your arms out to the sides up to shoulder height.',
      'Pause without shrugging.',
      'Lower slowly to your sides.',
    ],
    breathing: 'Breathe out as you raise. Breathe in as you lower.',
    cues: ['Lead with elbows', 'Shoulders down'],
    mistakes: [
      CoachingMistake(
        mistake: 'The shoulders shrug.',
        question: 'Did your shoulders stay away from your ears?',
        fix: 'Use a lighter weight and stop a little lower.',
      ),
      CoachingMistake(
        mistake: 'The body swings the weights up.',
        question: 'Did your body stay still?',
        fix: 'Use a lighter weight and start each rep from a dead stop.',
      ),
      CoachingMistake(
        mistake: 'The arms go above shoulder height.',
        question: 'Did you stop at shoulder height?',
        fix: 'Pause when your arms are level with your shoulders.',
      ),
    ],
    startsWithLift: true,
  ),
  'Dumbbell Overhead Triceps Extension': Coaching(
    rep: 'bend your elbows to lower the weight, then straighten them.',
    setup: [
      'Sit or stand tall and hold one dumbbell with both hands.',
      'Press it overhead with your arms straight and ribs down.',
    ],
    steps: [
      'Bend your elbows to lower the weight behind your head.',
      'Stop when you feel a comfortable stretch.',
      'Straighten your elbows to lift it back up.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you lift.',
    cues: ['Elbows point up', 'Ribs down'],
    mistakes: [
      CoachingMistake(
        mistake: 'The elbows flare wide.',
        question: 'Did your elbows stay pointing mostly forward and up?',
        fix: 'Bring them in closer and use a lighter weight.',
      ),
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your ribs stay down?',
        fix: 'Tighten your stomach, or sit with your back supported.',
      ),
      CoachingMistake(
        mistake: 'The weight comes close to the head.',
        question: 'Did the weight clear your head and neck?',
        fix:
            'Lower slowly behind your head, and use a weight you fully control.',
      ),
    ],
  ),
  'Single-Arm Overhead Press': Coaching(
    rep: 'press the weight up and lower it.',
    setup: [
      'Stand with your feet hip-width apart.',
      'Hold one dumbbell at shoulder height with your wrist straight.',
    ],
    steps: [
      'Press the dumbbell up until your arm is straight.',
      'Pause with your body upright.',
      'Lower it with control to your shoulder.',
    ],
    breathing: 'Breathe out as you press. Breathe in as you lower.',
    cues: ['Stay level', 'Ribs down'],
    mistakes: [
      CoachingMistake(
        mistake: 'The body leans to one side.',
        question: 'Did your body stay upright?',
        fix: 'Tighten your stomach and use a lighter weight.',
      ),
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your ribs stay down?',
        fix: 'Squeeze your glutes before each press.',
      ),
    ],
    oneSided: true,
    startsWithLift: true,
  ),
  'One-Arm Dumbbell Curl': Coaching(
    rep: 'curl up and lower back down.',
    setup: [
      'Stand tall with one dumbbell at your side, arm straight.',
      'Turn your palm forward and keep your elbow by your ribs.',
    ],
    steps: [
      'Curl the dumbbell toward your shoulder.',
      'Pause with your elbow still by your side.',
      'Lower slowly until your arm is straight.',
    ],
    breathing: 'Breathe out as you curl. Breathe in as you lower.',
    cues: ['Elbow stays put', 'No swinging'],
    mistakes: [
      CoachingMistake(
        mistake: 'The body leans or swings.',
        question: 'Did your body stay still?',
        fix: 'Use a lighter weight and stand tall.',
      ),
      CoachingMistake(
        mistake: 'The wrist bends back.',
        question: 'Did your wrist stay straight?',
        fix: 'Grip firmly and keep your knuckles in line with your forearm.',
      ),
    ],
    oneSided: true,
    startsWithLift: true,
  ),
  'Single-Arm Floor Press': Coaching(
    rep: 'press the weight up and lower it.',
    setup: [
      'Lie on your back with your knees bent and feet flat.',
      'Hold one dumbbell with your upper arm resting on the floor and wrist straight.',
    ],
    steps: [
      'Press the dumbbell straight up above your chest.',
      'Pause with your arm straight.',
      'Lower slowly until your upper arm touches the floor.',
    ],
    breathing: 'Breathe out as you press. Breathe in as you lower.',
    cues: ['Wrist over elbow', 'Hips flat'],
    mistakes: [
      CoachingMistake(
        mistake: 'The elbow drops hard onto the floor.',
        question: 'Did your arm touch down gently?',
        fix: 'Slow down as your arm gets near the floor.',
      ),
      CoachingMistake(
        mistake: 'The body rolls toward the weight.',
        question: 'Did your back and hips stay flat?',
        fix: 'Tighten your stomach and press your other arm against the floor.',
      ),
    ],
    oneSided: true,
    startsWithLift: true,
  ),
  'Dumbbell Single-Leg Deadlift': Coaching(
    rep: 'hinge forward and stand back up.',
    setup: [
      'Stand on one leg with that knee slightly bent.',
      'Hold one dumbbell in the opposite hand, and stand near a wall for balance.',
    ],
    steps: [
      'Hinge at your hips as your free leg reaches back.',
      'Lower the weight only as far as your back stays flat.',
      'Push through your standing foot to return upright.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you stand.',
    cues: ['Hips square', 'Flat back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips twist open.',
        question: 'Did your hips stay facing the floor?',
        fix: 'Point the toes of your back foot down and lower less far.',
      ),
      CoachingMistake(
        mistake: 'The back rounds to reach lower.',
        question: 'Did your back stay flat?',
        fix: 'Stop higher. Depth matters less than a flat back.',
      ),
      CoachingMistake(
        mistake: 'Balance breaks down.',
        question: 'Did you stay balanced enough to control the weight?',
        fix: 'Hold a wall with your free hand or practice without weight.',
      ),
    ],
    oneSided: true,
  ),
  'Goblet Reverse Lunge': Coaching(
    rep: 'step back, lower, and return to standing. Each side counts as 1 rep.',
    setup: [
      'Hold one dumbbell against your chest with both hands.',
      'Stand tall with your feet hip-width apart and clear space behind you.',
    ],
    steps: [
      'Step back and lower both knees, no farther than about 90 degrees.',
      'Drive through your front foot to stand and bring your feet together.',
      'Switch legs on the next rep.',
    ],
    breathing: 'Breathe in as you step back. Breathe out as you stand.',
    cues: ['Chest up', 'Push through front foot'],
    mistakes: [
      CoachingMistake(
        mistake: 'The front knee caves inward.',
        question: 'Did your front knee stay in line with your toes?',
        fix: 'Step back slightly wider and slow down.',
      ),
      CoachingMistake(
        mistake: 'The back knee hits the floor.',
        question: 'Did your back knee stop gently above the floor?',
        fix: 'Lower slowly and stop a little higher.',
      ),
      CoachingMistake(
        mistake: 'The chest drops forward.',
        question: 'Did your chest stay up?',
        fix: 'Take a comfortable step and keep the dumbbell close.',
      ),
    ],
  ),
};
