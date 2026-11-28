import '../../domain/coaching.dart';

const coreCoaching = <String, Coaching>{
  'Crunch': Coaching(
    rep: 'curl up and lower back down.',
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
  'Mountain Climber': Coaching(
    rep: 'one knee drive toward your chest. Each side counts as 1 rep.',
    setup: [
      'Start in a push-up position with your hands under your shoulders.',
      'Make your body straight from head to heels.',
    ],
    steps: [
      'Draw one knee toward your chest.',
      'Step or hop it back as the other knee comes forward.',
      'Keep alternating at a pace you control.',
    ],
    breathing: 'Breathe in a steady rhythm.',
    cues: ['Hips level', 'Hands under shoulders'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips bounce high.',
        question: 'Did your hips stay level?',
        fix: 'Slow down and step instead of hopping.',
      ),
      CoachingMistake(
        mistake: 'The shoulders drift behind the hands.',
        question: 'Did your shoulders stay over your hands?',
        fix: 'Push the floor away and reset your position.',
      ),
    ],
    timerOnly: true,
  ),
  'Dead Bug': Coaching(
    rep: 'lower one arm and the opposite leg, then return. Each side counts as 1 rep.',
    setup: [
      'Lie on your back with arms pointing up.',
      'Raise your knees over your hips, bent at about 90 degrees, and flatten your lower back.',
    ],
    steps: [
      'Slowly lower one arm overhead and the opposite leg toward the floor.',
      'Stop before your back lifts.',
      'Return and switch sides on the next rep.',
    ],
    breathing: 'Breathe out as you lower. Breathe in as you return.',
    cues: ['Lower back down', 'Move slowly'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches off the floor.',
        question: 'Did your lower back stay down?',
        fix: 'Lower less far, or move only your legs.',
      ),
      CoachingMistake(
        mistake: 'You rush through the reps.',
        question: 'Did you move slowly and stay in control?',
        fix: 'Follow the count and pause before returning.',
      ),
    ],
  ),
  'Bicycle Crunch': Coaching(
    rep: 'one shoulder turn toward the opposite knee. Each side counts as 1 rep.',
    setup: [
      'Lie on your back with knees bent and raised.',
      'Rest your fingertips beside your head.',
    ],
    steps: [
      'Lift your shoulders and turn one shoulder toward the opposite knee.',
      'Straighten the other leg.',
      'Switch sides in a slow pedaling motion.',
    ],
    breathing: 'Breathe out on each turn.',
    cues: ['Turn from your ribs', 'Slow pedals'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hands pull on the neck.',
        question: 'Did your neck stay relaxed?',
        fix: 'Cross your arms on your chest.',
      ),
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your lower back stay down?',
        fix: 'Keep your straight leg higher.',
      ),
      CoachingMistake(
        mistake: 'Only the elbows move.',
        question: 'Did your shoulder and ribs turn toward the knee?',
        fix: 'Slow down and rotate your upper body.',
      ),
    ],
    timerOnly: true,
  ),
  'Bird Dog': Coaching(
    rep: 'reach one arm and the opposite leg out, then return. Each side counts as 1 rep.',
    setup: [
      'Kneel on all fours with hands under shoulders and knees under hips.',
      'Keep your back flat.',
    ],
    steps: [
      'Extend one arm forward and the opposite leg back.',
      'Pause with your hips level.',
      'Return slowly and switch sides on the next rep.',
    ],
    breathing: 'Breathe out as you reach. Breathe in as you return.',
    cues: ['Hips level', 'Reach long'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips tip to one side.',
        question: 'Did your hips stay level?',
        fix: 'Lift your leg less high, or slide your toe along the floor.',
      ),
      CoachingMistake(
        mistake: 'The lower back sags.',
        question: 'Did your back stay flat?',
        fix: 'Tighten your stomach and reach back rather than up.',
      ),
    ],
    startsWithLift: true,
  ),
  'Flutter Kicks': Coaching(
    rep: 'one leg kicking up. Each side counts as 1 rep.',
    setup: [
      'Lie on your back with your legs straight.',
      'Rest your arms by your sides and press your lower back down.',
    ],
    steps: [
      'Lift your legs off the floor.',
      'Kick up and down in small, quick motions.',
      'Stop when your back starts to lift.',
    ],
    breathing: 'Breathe steadily.',
    cues: ['Lower back down', 'Small kicks'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your lower back stay down?',
        fix: 'Raise your legs higher or bend your knees.',
      ),
      CoachingMistake(
        mistake: 'The neck strains.',
        question: 'Did your neck stay relaxed?',
        fix: 'Keep your head on the floor.',
      ),
    ],
    timerOnly: true,
  ),
  'Side Plank': Coaching(
    setup: [
      'Lie on your side with your elbow under your shoulder.',
      'Stack your feet, or stagger them for balance.',
    ],
    steps: [
      'Lift your hips until your body is straight.',
      'Hold still.',
      'Lower gently when you can no longer stay straight.',
    ],
    breathing: 'Take slow, steady breaths.',
    cues: ['Hips high', 'Push the floor away'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips sag.',
        question: 'Did your hips stay up?',
        fix: 'Bend your knees and hold the plank from your knees.',
      ),
      CoachingMistake(
        mistake: 'The body rolls forward or back.',
        question: 'Did your shoulders and hips stay stacked?',
        fix: 'Put your top hand on the floor for balance.',
      ),
      CoachingMistake(
        mistake: 'The shoulder feels strained.',
        question: 'Did your shoulder feel comfortable?',
        fix: 'Move your elbow directly under it. Stop if it hurts.',
      ),
    ],
    oneSided: true,
  ),
  'Reverse Crunch': Coaching(
    rep: 'curl up and lower back down.',
    setup: [
      'Lie on your back with arms by your sides.',
      'Bend your knees and raise them over your hips.',
    ],
    steps: [
      'Curl your knees toward your chest, lifting your hips slightly.',
      'Pause.',
      'Lower your hips slowly.',
    ],
    breathing: 'Breathe out as you curl. Breathe in as you lower.',
    cues: ['Curl the hips', 'No swinging'],
    mistakes: [
      CoachingMistake(
        mistake: 'The legs swing for momentum.',
        question: 'Did you move without swinging?',
        fix: 'Make the lift smaller and slower.',
      ),
      CoachingMistake(
        mistake: 'The neck or arms strain to lift.',
        question: 'Did your neck stay relaxed?',
        fix: 'Lift less high.',
      ),
    ],
    startsWithLift: true,
  ),
  'Hollow Hold': Coaching(
    setup: [
      'Lie on your back with arms by your sides.',
      'Press your lower back into the floor.',
    ],
    steps: [
      'Lift your shoulders and legs a little off the floor.',
      'Reach long and hold.',
      'Lower when your back starts to lift.',
    ],
    breathing: 'Take small, steady breaths.',
    cues: ['Lower back down', 'Ribs toward hips'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your lower back stay pressed down?',
        fix: 'Bend your knees or raise your legs higher.',
      ),
      CoachingMistake(
        mistake: 'The neck strains.',
        question: 'Did your neck stay relaxed?',
        fix: 'Tuck your chin slightly, or rest your head down.',
      ),
      CoachingMistake(
        mistake: 'Breath is held.',
        question: 'Did you keep breathing?',
        fix: 'Choose an easier leg position.',
      ),
    ],
  ),
  'Leg Raise': Coaching(
    rep: 'raise your legs and lower them.',
    setup: [
      'Lie on your back with legs straight.',
      'Rest your arms by your sides and press your lower back down.',
    ],
    steps: [
      'Raise your legs toward vertical.',
      'Pause.',
      'Lower slowly, stopping before your back arches.',
    ],
    breathing: 'Breathe out as you raise. Breathe in as you lower.',
    cues: ['Lower back down', 'Slow on the way down'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your lower back stay down?',
        fix: 'Bend your knees and lower less far.',
      ),
      CoachingMistake(
        mistake: 'The legs drop fast.',
        question: 'Did you lower with control?',
        fix: 'Count three seconds down.',
      ),
    ],
    startsWithLift: true,
  ),
  'Plank Shoulder Tap': Coaching(
    rep: 'one tap on one shoulder. Each side counts as 1 rep.',
    setup: [
      'Start in a high plank with hands under your shoulders.',
      'Set your feet wider than your hips.',
    ],
    steps: [
      'Lift one hand and tap the opposite shoulder.',
      'Place it back down.',
      'Alternate hands at a steady pace.',
    ],
    breathing: 'Breathe steadily.',
    cues: ['Hips still', 'Wide feet'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips rock.',
        question: 'Did your hips stay still?',
        fix: 'Widen your feet, slow down, or do it from your knees.',
      ),
      CoachingMistake(
        mistake: 'The hips sag or pike.',
        question: 'Did your body stay in a straight line?',
        fix: 'Squeeze your glutes and stomach.',
      ),
    ],
    timerOnly: true,
  ),
  'Plank to Push-Up': Coaching(
    rep: 'go up to a high plank and back down to your forearms.',
    setup: [
      'Start in a forearm plank with your feet about hip-width apart.',
      'Make your body straight.',
    ],
    steps: [
      'Place one hand down and then the other to rise to a high plank.',
      'Lower back to your forearms one arm at a time.',
      'Change which arm leads.',
    ],
    breathing: 'Breathe steadily.',
    cues: ['Hips still', 'Switch lead arm'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips swing side to side.',
        question: 'Did your hips stay level?',
        fix: 'Widen your feet or do it from your knees.',
      ),
      CoachingMistake(
        mistake: 'The hands land far from the shoulders.',
        question: 'Did your hands go under your shoulders?',
        fix: 'Slow down and place each hand carefully.',
      ),
    ],
    timerOnly: true,
  ),
  'Russian Twist': Coaching(
    rep: 'one turn to one side. Each side counts as 1 rep.',
    setup: [
      'Sit with knees bent and lean back with a straight back.',
      'Hold the ball at your chest. Lift your feet only if you can stay steady.',
    ],
    steps: [
      'Turn your chest to one side, bringing the ball with it.',
      'Turn through the center to the other side.',
      'Keep going at a controlled pace.',
    ],
    breathing: 'Breathe out on each turn.',
    cues: ['Turn your chest', 'Back long'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay long?',
        fix: 'Sit more upright and keep your heels down.',
      ),
      CoachingMistake(
        mistake: 'Only the arms move.',
        question: 'Did your chest turn with the ball?',
        fix: 'Keep the ball in front of your chest and rotate your ribs.',
      ),
    ],
    timerOnly: true,
  ),
  'Medicine Ball Wood Chop': Coaching(
    rep: 'bring the ball down across your body and back up.',
    setup: [
      'Stand with feet wider than your hips and clear space around you.',
      'Hold the ball high beside one shoulder.',
    ],
    steps: [
      'Bring the ball diagonally down across your body toward the opposite knee.',
      'Let your hips and back foot turn with it.',
      'Lift it back along the same path.',
    ],
    breathing: 'Breathe out as you chop down. Breathe in as you lift.',
    cues: ['Turn with your hips', 'Flat back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds and twists.',
        question: 'Did your back stay flat?',
        fix: 'Bend your knees, pivot your back foot and use a lighter ball.',
      ),
      CoachingMistake(
        mistake: 'The knees cave inward.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Slow down and make the path shorter.',
      ),
    ],
    oneSided: true,
  ),
  'Hanging Knee Raise': Coaching(
    rep: 'bring your knees up and lower them.',
    setup: [
      'Check that the bar is secure.',
      'Hang with straight arms and shoulders drawn slightly down, using a step to get on.',
    ],
    steps: [
      'Bring your knees toward your chest.',
      'Pause without swinging.',
      'Lower your legs slowly.',
    ],
    breathing: 'Breathe out as you raise. Breathe in as you lower.',
    cues: ['No swinging', 'Slow legs down'],
    mistakes: [
      CoachingMistake(
        mistake: 'The body swings.',
        question: 'Did your body stay still?',
        fix: 'Pause at the bottom of each rep and lift your knees less high.',
      ),
      CoachingMistake(
        mistake: 'The grip gives out suddenly.',
        question: 'Did you step down while still in control?',
        fix: 'Do fewer reps and use your step.',
      ),
    ],
    startsWithLift: true,
  ),
  'Dumbbell Side Bend': Coaching(
    rep: 'bend to the side and return upright.',
    setup: [
      'Stand tall with one dumbbell at your side.',
      'Rest your other hand on your hip.',
    ],
    steps: [
      'Bend sideways toward the weight, only as far as is comfortable.',
      'Pause.',
      'Return to standing upright.',
    ],
    breathing: 'Breathe in as you bend. Breathe out as you rise.',
    cues: ['Straight to the side', 'Move slowly'],
    mistakes: [
      CoachingMistake(
        mistake: 'The body tips forward or twists.',
        question: 'Did you bend straight to the side?',
        fix: 'Imagine sliding along a wall behind you.',
      ),
      CoachingMistake(
        mistake: 'You lean far past upright.',
        question: 'Did you stop when you were standing tall?',
        fix: 'Finish each rep with shoulders level.',
      ),
    ],
    oneSided: true,
  ),
  'Back Extension': Coaching(
    rep: 'lift your chest and lower it.',
    setup: [
      'Lie face down with your legs straight.',
      'Rest your hands under your chin or by your sides.',
    ],
    steps: [
      'Lift your chest a few inches while your feet stay down.',
      'Pause while looking at the floor.',
      'Lower slowly.',
    ],
    breathing: 'Breathe out as you lift. Breathe in as you lower.',
    cues: ['Small lift', 'Look down'],
    mistakes: [
      CoachingMistake(
        mistake: 'You lift as high as you can.',
        question: 'Did your lower back feel comfortable?',
        fix: 'Lift only a few inches. Stop if it hurts.',
      ),
      CoachingMistake(
        mistake: 'The neck cranes up.',
        question: 'Did your eyes stay on the floor?',
        fix: 'Keep your head in line with your back.',
      ),
    ],
    startsWithLift: true,
  ),
};
