import '../../domain/coaching.dart';

const strengthEquipmentCoaching = <String, Coaching>{
  'Barbell Squat': Coaching(
    rep: 'squat down and stand back up.',
    setup: [
      'In a rack, set the hooks at upper-chest height and the safety bars just below your lowest squat position.',
      'Rest the bar on your upper back, not on your neck.',
      'Stand up to lift it off the hooks, step back, and check you are between the safety bars.',
      'Stand with your feet about shoulder-width apart, toes slightly out.',
    ],
    steps: [
      'Take a breath and tighten your stomach.',
      'Bend your hips and knees to sit down between your heels.',
      'Go as low as you can with a flat back, aiming for thighs parallel.',
      'Drive through your whole foot to stand up.',
      'After the last rep, walk forward until the bar rests in the hooks.',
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
  'Barbell Deadlift': Coaching(
    rep: 'stand up with the weight and lower it back down.',
    setup: [
      'Stand with your feet hip-width apart and the bar over the middle of your feet.',
      'Hinge down and grip the bar just outside your legs.',
      'Flatten your back and bring your shins to the bar.',
    ],
    steps: [
      'Brace, then push through the floor to stand, keeping the bar close.',
      'Stand tall without leaning back.',
      'Push your hips back, then bend your knees to lower the bar under control.',
    ],
    breathing:
        'Breathe in and brace before each lift. Breathe out near the top.',
    cues: ['Bar stays close', 'Flat back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat?',
        fix:
            'Reset before each rep, use a lighter load, or raise the bar on blocks.',
      ),
      CoachingMistake(
        mistake: 'The hips shoot up first.',
        question: 'Did your hips and chest rise together?',
        fix: 'Think of pushing the floor away while keeping your chest up.',
      ),
      CoachingMistake(
        mistake: 'You lean back at the top.',
        question: 'Did you finish standing straight?',
        fix: 'Squeeze your glutes and stop when you are upright.',
      ),
    ],
    startsWithLift: true,
  ),
  'Barbell Bent-Over Row': Coaching(
    rep: 'pull the weight in and lower it.',
    setup: [
      'Hold the bar with your hands just wider than your legs.',
      'Soften your knees and hinge forward with a flat back.',
      'Let the bar hang below your shoulders.',
    ],
    steps: [
      'Pull the bar to your lower ribs.',
      'Squeeze your shoulder blades.',
      'Lower slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as you lower.',
    cues: ['Flat back', 'Pull to lower ribs'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat?',
        fix: 'Bend your knees more, hinge a little higher and use less weight.',
      ),
      CoachingMistake(
        mistake: 'The torso bounces up to move the bar.',
        question: 'Did your chest stay at the same angle?',
        fix: 'Use a lighter load and pull smoothly.',
      ),
      CoachingMistake(
        mistake: 'The shoulders shrug.',
        question: 'Did your shoulders stay away from your ears?',
        fix: 'Lead with your elbows toward your hips.',
      ),
    ],
    startsWithLift: true,
  ),
  'Barbell Overhead Press': Coaching(
    rep: 'press the weight up and lower it.',
    setup: [
      'Start with the bar in a rack at upper-chest height.',
      'Grip it just wider than your shoulders and hold it at your collarbones.',
      'Stand with your feet hip-width apart.',
    ],
    steps: [
      'Brace and press the bar straight up.',
      'Move your head back to let it pass, then finish with the bar over your shoulders.',
      'Lower it with control to your upper chest.',
    ],
    breathing:
        'Breathe in and brace before pressing. Breathe out near the top.',
    cues: ['Squeeze glutes', 'Ribs down'],
    mistakes: [
      CoachingMistake(
        mistake: 'You lean back and arch.',
        question: 'Did your ribs stay down?',
        fix: 'Squeeze your glutes and stomach, and use less weight.',
      ),
      CoachingMistake(
        mistake: 'The wrists bend far back.',
        question: 'Did your wrists stay stacked over your elbows?',
        fix: 'Hold the bar low in your palms.',
      ),
      CoachingMistake(
        mistake: 'The bar travels forward.',
        question: 'Did the bar finish over your shoulders?',
        fix: 'Move your head through once the bar passes your forehead.',
      ),
    ],
    startsWithLift: true,
  ),
  'Kettlebell Swing': Coaching(
    rep: 'swing the bell up and back between your legs.',
    setup: [
      'Stand with feet wider than your hips and the bell a little ahead of you.',
      'Hinge with a flat back and grip the handle with both hands.',
      'Clear plenty of space around you.',
    ],
    steps: [
      'Pull the bell back between your legs.',
      'Snap your hips forward so the bell floats to chest height.',
      'Let it fall, then hinge to guide it back.',
    ],
    breathing:
        'Breathe out sharply as your hips snap. Breathe in as the bell falls.',
    cues: ['Hips, not arms', 'Flat back'],
    mistakes: [
      CoachingMistake(
        mistake: 'It turns into a squat.',
        question: 'Did the movement come from your hips?',
        fix: 'Push your hips back farther and bend your knees less.',
      ),
      CoachingMistake(
        mistake: 'The arms lift the bell.',
        question: 'Did your arms stay relaxed?',
        fix: 'Let your hips drive the swing and stop at chest height.',
      ),
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat?',
        fix: 'Stop, set the bell down and practice the hinge with less weight.',
      ),
    ],
    timerOnly: true,
  ),
  'Kettlebell Deadlift': Coaching(
    rep: 'stand up with the weight and lower it back down.',
    setup: [
      'Place the bell between your feet, level with your ankles.',
      'Hinge down with a flat back and grip the handle with both hands.',
    ],
    steps: [
      'Push through your feet to stand tall with the bell.',
      'Squeeze your glutes at the top.',
      'Push your hips back to set the bell down gently.',
    ],
    breathing: 'Breathe out as you stand. Breathe in as you lower.',
    cues: ['Flat back', 'Push the floor away'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat?',
        fix: 'Raise the bell on a sturdy block or bend your knees a bit more.',
      ),
      CoachingMistake(
        mistake: 'The bell sits too far forward.',
        question: 'Did the bell stay between your feet?',
        fix: 'Set it level with your ankles before each rep.',
      ),
    ],
    startsWithLift: true,
  ),
  'Kettlebell Press': Coaching(
    rep: 'press the weight up and lower it.',
    setup: [
      'Hold the bell at your shoulder with the weight resting on the back of your forearm.',
      'Stand with feet hip-width apart and wrist straight.',
    ],
    steps: [
      'Press the bell overhead until your arm is straight.',
      'Pause with your body upright.',
      'Lower it with control to your shoulder.',
    ],
    breathing: 'Breathe out as you press. Breathe in as you lower.',
    cues: ['Wrist straight', 'Ribs down'],
    mistakes: [
      CoachingMistake(
        mistake: 'The wrist bends back.',
        question: 'Did your wrist stay straight?',
        fix: 'Set the handle diagonally across the heel of your palm.',
      ),
      CoachingMistake(
        mistake: 'The body leans to the side or arches.',
        question: 'Did your body stay upright?',
        fix: 'Brace your stomach and glutes, or use a lighter bell.',
      ),
    ],
    oneSided: true,
    startsWithLift: true,
  ),
  'Kettlebell Row': Coaching(
    rep: 'pull the weight in and lower it.',
    setup: [
      'Rest one hand on a bench, chair or your thigh.',
      'Hinge forward with a flat back and let the bell hang below your shoulder.',
    ],
    steps: [
      'Pull the bell toward your hip.',
      'Pause with your elbow close to your side.',
      'Lower slowly.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as you lower.',
    cues: ['Elbow to hip', 'Flat back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The chest twists open.',
        question: 'Did your chest stay facing the floor?',
        fix: 'Use a lighter bell and move only your arm and shoulder blade.',
      ),
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat?',
        fix: 'Push your hips back and use your free hand for support.',
      ),
    ],
    oneSided: true,
    startsWithLift: true,
  ),
  'Band Row': Coaching(
    rep: 'pull the handles in and return.',
    setup: [
      'Fix the band to a solid anchor at about stomach height and check it will not slip.',
      'Stand or sit facing it with arms straight and light tension.',
    ],
    steps: [
      'Pull the handles toward your ribs.',
      'Squeeze your shoulder blades.',
      'Return slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as you return.',
    cues: ['Elbows close', 'Stay tall'],
    mistakes: [
      CoachingMistake(
        mistake: 'You lean back to pull.',
        question: 'Did your body stay upright?',
        fix: 'Stand closer to the anchor or use a lighter band.',
      ),
      CoachingMistake(
        mistake: 'The shoulders shrug.',
        question: 'Did your shoulders stay down?',
        fix: 'Pull your elbows toward your back pockets.',
      ),
    ],
    startsWithLift: true,
  ),
  'Band Pull-Apart': Coaching(
    rep: 'pull your hands apart and return.',
    setup: [
      'Check the band for tears.',
      'Hold it in front of your chest with straight arms and light tension.',
    ],
    steps: [
      'Pull your hands apart until your arms are out to the sides.',
      'Squeeze your shoulder blades.',
      'Return slowly.',
    ],
    breathing: 'Breathe out as you pull apart. Breathe in as you return.',
    cues: ['Shoulders down', 'Slow return'],
    mistakes: [
      CoachingMistake(
        mistake: 'The shoulders shrug.',
        question: 'Did your shoulders stay away from your ears?',
        fix: 'Hold the band wider to reduce the tension.',
      ),
      CoachingMistake(
        mistake: 'The ribs flare and back arches.',
        question: 'Did your ribs stay down?',
        fix: 'Tighten your stomach and use less tension.',
      ),
    ],
    startsWithLift: true,
  ),
  'Band Chest Press': Coaching(
    rep: 'press the handles forward and bring them back.',
    setup: [
      'Fix the band behind you to a solid anchor at about chest height and check it will not slip.',
      'Hold the handles beside your chest. Stagger your feet for balance.',
    ],
    steps: [
      'Press the handles forward until your arms are straight.',
      'Pause.',
      'Bring them back slowly beside your chest.',
    ],
    breathing: 'Breathe out as you press. Breathe in as you return.',
    cues: ['Ribs down', 'Slow return'],
    mistakes: [
      CoachingMistake(
        mistake: 'You lean forward to push.',
        question: 'Did your body stay still?',
        fix: 'Use a lighter band or stand closer to the anchor.',
      ),
      CoachingMistake(
        mistake: 'The elbows flare high.',
        question: 'Did your elbows stay a bit below your shoulders?',
        fix: 'Angle your elbows down slightly.',
      ),
    ],
    startsWithLift: true,
  ),
  'Band Face Pull': Coaching(
    rep: 'pull the handles in and return.',
    setup: [
      'Fix the band to a solid anchor at about face height and check it will not slip.',
      'Hold it with straight arms and light tension.',
    ],
    steps: [
      'Pull toward your face with your elbows high and wide.',
      'Squeeze your shoulder blades.',
      'Return slowly.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as you return.',
    cues: ['Elbows high', 'Pull gently'],
    mistakes: [
      CoachingMistake(
        mistake: 'You lean back to pull.',
        question: 'Did your body stay still?',
        fix: 'Use less tension.',
      ),
      CoachingMistake(
        mistake: 'The band pulls you around or toward your eyes.',
        question: 'Did you control the band the whole way?',
        fix: 'Step closer to the anchor and stop short of your face.',
      ),
    ],
    startsWithLift: true,
  ),
  'Band Curl': Coaching(
    rep: 'curl up and lower back down.',
    setup: [
      'Stand securely on the middle of the band with both feet.',
      'Hold the handles with arms straight and palms forward.',
    ],
    steps: [
      'Curl the handles toward your shoulders.',
      'Pause with your elbows by your sides.',
      'Lower slowly.',
    ],
    breathing: 'Breathe out as you curl. Breathe in as you lower.',
    cues: ['Elbows stay put', 'Feet planted on band'],
    mistakes: [
      CoachingMistake(
        mistake: 'The elbows drift forward.',
        question: 'Did your elbows stay by your sides?',
        fix: 'Stop the curl a little lower.',
      ),
      CoachingMistake(
        mistake: 'The band shifts under your feet.',
        question: 'Did the band stay secure?',
        fix: 'Stop, center it under both feet and keep your weight on it.',
      ),
    ],
    startsWithLift: true,
  ),
  'Medicine Ball Squat to Press': Coaching(
    rep: 'squat, stand, press overhead, and return the weight to the start.',
    setup: [
      'Stand with feet shoulder-width apart and clear space overhead.',
      'Hold the ball at your chest with both hands.',
    ],
    steps: [
      'Squat down with your heels on the floor and chest up.',
      'Drive up to stand.',
      'Press the ball overhead, then bring it back to your chest.',
    ],
    breathing: 'Breathe in as you squat. Breathe out as you stand and press.',
    cues: ['Heels down', 'Stand, then press'],
    mistakes: [
      CoachingMistake(
        mistake: 'The knees cave inward.',
        question: 'Did your knees follow your toes?',
        fix: 'Push your knees outward and use a lighter ball.',
      ),
      CoachingMistake(
        mistake: 'The lower back arches overhead.',
        question: 'Did your ribs stay down?',
        fix:
            'Tighten your stomach and press only as high as you can without arching.',
      ),
    ],
  ),
};
