import '../../domain/coaching.dart';

const gymGearCoaching = <String, Coaching>{
  'Exercise Bike Ride': Coaching(
    setup: [
      'Set the seat so your knee is slightly bent at the bottom of the pedal stroke.',
      'Secure your feet in the straps if there are any.',
    ],
    steps: [
      'Start with easy pedaling and low resistance.',
      'Raise the resistance to a talking pace.',
      'Keep your shoulders relaxed.',
      'Ease off before you stop.',
    ],
    breathing: 'Breathe steadily. If you cannot talk, slow down.',
    cues: ['Talking pace', 'Relax shoulders'],
    timerOnly: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The seat is too low or too high.',
        question: 'Did your knees move comfortably without your hips rocking?',
        fix: 'Adjust the seat height.',
      ),
      CoachingMistake(
        mistake: 'You hunch and grip hard.',
        question: 'Did your shoulders and hands stay relaxed?',
        fix: 'Sit a bit taller and loosen your grip.',
      ),
    ],
  ),
  'Elliptical Stride': Coaching(
    setup: [
      'Hold the fixed handles while you step on.',
      'Start with low resistance.',
    ],
    steps: [
      'Begin with slow, smooth strides.',
      'Move to a talking pace.',
      'Stand tall and use the moving handles if you like.',
      'Slow down and let the pedals stop before stepping off.',
    ],
    breathing: 'Breathe steadily. If you cannot talk, slow down.',
    cues: ['Talking pace', 'Stand tall'],
    timerOnly: true,
    mistakes: [
      CoachingMistake(
        mistake: 'You lean your weight on the handles.',
        question: 'Did your legs carry your weight?',
        fix: 'Lower the resistance and stand tall.',
      ),
      CoachingMistake(
        mistake: 'You step off while the pedals move.',
        question: 'Did the pedals stop before you got off?',
        fix: 'Slow to a stop first.',
      ),
    ],
  ),
  'Rowing Machine Row': Coaching(
    setup: [
      'Strap your feet in with the strap over the widest part of the foot.',
      'Set a low or middle damper setting.',
      'Sit tall and hold the handle.',
    ],
    steps: [
      'Push with your legs first.',
      'Then lean back slightly and pull the handle to your lower ribs.',
      'Return arms first, then body, then bend your knees.',
      'Keep a steady, relaxed rhythm.',
    ],
    breathing: 'Breathe steadily. If you cannot talk, slow down.',
    cues: ['Legs, body, arms', 'Slow return'],
    timerOnly: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The arms pull before the legs push.',
        question: 'Did your legs start each stroke?',
        fix: 'Say legs, body, arms in your head.',
      ),
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did you stay tall through the stroke?',
        fix: 'Slow down and shorten the reach.',
      ),
    ],
  ),
  'Stair Climber Climb': Coaching(
    setup: ['Hold the rails while you step on.', 'Start on the slowest level.'],
    steps: [
      'Place your whole foot on each step where possible.',
      'Raise the speed to a talking pace.',
      'Stand tall with light hands on the rails.',
      'Stop the stairs before stepping off.',
    ],
    breathing: 'Breathe steadily. If you cannot talk, slow down.',
    cues: ['Talking pace', 'Light hands'],
    timerOnly: true,
    mistakes: [
      CoachingMistake(
        mistake: 'You hang your weight on the rails.',
        question: 'Did your legs carry your weight?',
        fix: 'Slow down until you can stand tall.',
      ),
      CoachingMistake(
        mistake: 'The pace leaves you gasping.',
        question: 'Could you still say a short sentence?',
        fix: 'Drop a level.',
      ),
    ],
  ),
  'Battle Rope Waves': Coaching(
    setup: [
      'Check the space around the ropes is clear and the anchor is secure.',
      'Hold an end in each hand and step back until there is a little slack.',
      'Bend your knees and hips slightly, back flat.',
    ],
    steps: [
      'Raise one hand as you lower the other.',
      'Keep the waves quick and even.',
      'Stay in your half squat.',
      'Rest if your form breaks down.',
    ],
    breathing: 'Breathe steadily in a rhythm.',
    cues: ['Flat back', 'Even waves'],
    timerOnly: true,
    mistakes: [
      CoachingMistake(
        mistake: 'You stand up and round your shoulders.',
        question: 'Did you stay in a half squat with a flat back?',
        fix: 'Sit your hips back and slow down.',
      ),
      CoachingMistake(
        mistake: 'You hold your breath.',
        question: 'Did you keep breathing?',
        fix: 'Slow the waves and breathe out regularly.',
      ),
    ],
  ),
  'Battle Rope Slams': Coaching(
    setup: [
      'Check the space is clear and the anchor is secure.',
      'Hold an end in each hand with your feet shoulder-width apart.',
    ],
    steps: [
      'Lift both hands to about head height as you stand.',
      'Slam the ropes down while you sit your hips back.',
      'Repeat at a pace you can control.',
    ],
    breathing: 'Breathe in as you lift. Breathe out as you slam.',
    cues: ['Flat back', 'Hips drop with slam'],
    timerOnly: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds on the slam.',
        question: 'Did you bend at your hips and knees?',
        fix: 'Squat the slam down and slow the pace.',
      ),
      CoachingMistake(
        mistake: 'You lean back to lift.',
        question: 'Did your ribs stay down at the top?',
        fix: 'Lift only to head height.',
      ),
    ],
  ),
  'Box Jump': Coaching(
    setup: [
      'Use a stable box on a non-slip floor. Start low.',
      'Stand a short step from the box with your feet hip-width apart.',
    ],
    steps: [
      'Dip your hips and swing your arms back.',
      'Jump and land with your whole feet on the box, knees soft.',
      'Stand tall.',
      'Step down one foot at a time.',
    ],
    breathing: 'Breathe out as you jump. Reset your breath between jumps.',
    cues: ['Land softly', 'Step down'],
    timerOnly: true,
    mistakes: [
      CoachingMistake(
        mistake: 'You jump back down.',
        question: 'Did you step down every time?',
        fix: 'Always step down to spare your joints.',
      ),
      CoachingMistake(
        mistake: 'You clip the edge or land in a deep crouch.',
        question: 'Did your whole feet land easily?',
        fix: 'Use a lower box, or do step-ups.',
      ),
    ],
  ),
  'Plyo Box Step-Up': Coaching(
    rep:
        'step up and back down, leading with one leg. Each side counts as 1 rep.',
    setup: [
      'Use a stable box low enough that your knee is no higher than your hip.',
      'Stand close, facing the box.',
    ],
    steps: [
      'Place your whole foot on the box.',
      'Press through it to stand tall on top.',
      'Step down with control.',
      'Switch the leading leg.',
    ],
    breathing: 'Breathe out as you step up. Breathe in as you step down.',
    cues: ['Whole foot on box', 'Stand tall'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'You push off hard with the bottom foot.',
        question: 'Did the top leg do the work?',
        fix: 'Use a lower box.',
      ),
      CoachingMistake(
        mistake: 'The front knee caves inward.',
        question: 'Did your knee stay in line with your toes?',
        fix: 'Slow down and push the knee out.',
      ),
    ],
  ),
  'Box Squat': Coaching(
    rep: 'sit back to touch the box and stand up.',
    setup: [
      'Place a sturdy box behind you where it cannot slide.',
      'Stand just in front with your feet shoulder-width apart.',
    ],
    steps: [
      'Push your hips back and bend your knees.',
      'Touch the box lightly without flopping.',
      'Press through your whole foot to stand.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you stand.',
    cues: ['Touch, do not flop', 'Chest up'],
    mistakes: [
      CoachingMistake(
        mistake: 'You drop onto the box.',
        question: 'Did you touch it softly?',
        fix: 'Lower more slowly, or use a higher box.',
      ),
      CoachingMistake(
        mistake: 'You rock back to get up.',
        question: 'Did you stand without rocking?',
        fix: 'Use a higher box.',
      ),
    ],
  ),
  'Suspension Squat': Coaching(
    rep: 'squat down and stand back up.',
    setup: [
      'Check that the anchor is solid and rated to hold your weight.',
      'Face the anchor and hold the handles with a little tension.',
      'Stand with your feet shoulder-width apart.',
    ],
    steps: [
      'Sit your hips back and down.',
      'Use the straps only for balance.',
      'Press through your whole foot to stand.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you stand.',
    cues: ['Legs do the work', 'Knees follow toes'],
    mistakes: [
      CoachingMistake(
        mistake: 'The arms pull you up.',
        question: 'Did your legs do most of the work?',
        fix: 'Do not go as low.',
      ),
      CoachingMistake(
        mistake: 'The heels lift.',
        question: 'Did your heels stay down?',
        fix: 'Sit your hips further back.',
      ),
    ],
  ),
  'Suspension Chest Press': Coaching(
    rep: 'lower your chest and press back up.',
    setup: [
      'Check that the anchor is solid and rated to hold your weight.',
      'Face away with straight arms holding the handles.',
      'Walk your feet back until you lean in. More upright is easier.',
    ],
    steps: [
      'Make your body straight from head to heels.',
      'Bend your elbows and lower your chest between your hands.',
      'Press back to straight arms.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you press.',
    cues: ['Body like a plank', 'Start upright'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips sag.',
        question: 'Did your body stay straight?',
        fix: 'Stand more upright and tighten your stomach.',
      ),
      CoachingMistake(
        mistake: 'The shoulders go too deep.',
        question: 'Did your shoulders feel comfortable?',
        fix: 'Stop higher.',
      ),
    ],
  ),
  'Suspension Biceps Curl': Coaching(
    rep: 'curl your body toward your hands and lower back.',
    setup: [
      'Check that the anchor is solid and rated to hold your weight.',
      'Face the anchor, palms up, arms straight at shoulder height.',
      'Walk your feet forward a little. More upright is easier.',
    ],
    steps: [
      'Keep your elbows high and still.',
      'Bend your elbows to bring your forehead toward your hands.',
      'Lower slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you curl. Breathe in as you lower.',
    cues: ['Elbows stay high', 'Body straight'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The elbows drop and it becomes a row.',
        question: 'Did your elbows stay up?',
        fix: 'Stand more upright.',
      ),
      CoachingMistake(
        mistake: 'The hips sag.',
        question: 'Did your body stay straight?',
        fix: 'Squeeze your glutes.',
      ),
    ],
  ),
  'Stability Ball Crunch': Coaching(
    rep: 'crunch up and lower back.',
    setup: [
      'Use the ball on a non-slip floor.',
      'Sit on it, then walk your feet forward until your lower back rests on it.',
      'Set your feet wide and cross your arms or touch your head lightly.',
    ],
    steps: [
      'Tighten your stomach.',
      'Curl your upper body up.',
      'Pause, then lower slowly.',
    ],
    breathing: 'Breathe out as you curl up. Breathe in as you lower.',
    cues: ['Feet wide', 'Curl, do not sit up'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The ball rolls around.',
        question: 'Did the ball stay still?',
        fix: 'Widen your feet and make the movement smaller.',
      ),
      CoachingMistake(
        mistake: 'The hands pull on the neck.',
        question: 'Did your neck stay relaxed?',
        fix: 'Cross your arms on your chest.',
      ),
    ],
  ),
  'Stability Ball Leg Curl': Coaching(
    rep: 'curl the ball in and roll it back out.',
    setup: [
      'Lie on your back with your heels on top of the ball.',
      'Spread your arms on the floor for balance.',
      'Lift your hips so your body is straight.',
    ],
    steps: [
      'Keep your hips up.',
      'Bend your knees to roll the ball toward you.',
      'Roll it back out slowly.',
    ],
    breathing: 'Breathe out as you curl. Breathe in as you roll out.',
    cues: ['Hips stay up', 'Slow roll out'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The hips sag.',
        question: 'Did your hips stay lifted?',
        fix: 'Rest on the floor between reps.',
      ),
      CoachingMistake(
        mistake: 'The ball slides off to one side.',
        question: 'Did the ball stay under control?',
        fix: 'Move your arms wider and slow down.',
      ),
    ],
  ),
  'Foam Roll Upper Back': Coaching(
    setup: [
      'Lie on your back with the roller under your shoulder blades, knees bent.',
      'Support your head with your hands.',
    ],
    steps: [
      'Lift your hips a little.',
      'Roll slowly between the middle of your back and the top of your shoulder blades.',
      'Pause on a tight spot until the time is up.',
    ],
    breathing: 'Breathe slowly and let the muscle relax.',
    cues: ['Upper back only', 'Support your head'],
    timerOnly: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The roller moves to the lower back or neck.',
        question: 'Did it stay on your upper back?',
        fix: 'Shorten the roll.',
      ),
      CoachingMistake(
        mistake: 'The neck strains.',
        question: 'Was your neck relaxed?',
        fix: 'Rest your head in your hands and lower your hips.',
      ),
    ],
  ),
  'Foam Roll Calves': Coaching(
    setup: [
      'Sit with your legs out and the roller under your calves.',
      'Place your hands on the floor behind you.',
    ],
    steps: [
      'Lift your hips if comfortable.',
      'Roll slowly from just above your ankles to just below your knees.',
      'Pause on a tight spot until the time is up.',
    ],
    breathing: 'Breathe slowly and let the muscle relax.',
    cues: ['Slow rolls', 'Stay below the knee'],
    timerOnly: true,
    mistakes: [
      CoachingMistake(
        mistake: 'Rolling into the back of the knee.',
        question: 'Did you stay on the calf muscle?',
        fix: 'Stop below the knee.',
      ),
      CoachingMistake(
        mistake: 'The pressure causes sharp pain.',
        question: 'Did it feel manageable?',
        fix: 'Keep your hips on the floor.',
      ),
    ],
  ),
  'Foam Roll Glutes': Coaching(
    setup: [
      'Sit on the roller with your hands behind you.',
      'Cross one ankle over the other knee and lean toward the crossed side.',
    ],
    steps: [
      'Roll slowly over the muscle of that side.',
      'Pause on a tight spot.',
      'Keep your hands on the floor for support.',
    ],
    breathing: 'Breathe slowly and let the muscle relax.',
    cues: ['Slow rolls', 'No tingling'],
    oneSided: true,
    timerOnly: true,
    mistakes: [
      CoachingMistake(
        mistake: 'Pain shoots down the leg.',
        question: 'Did the pressure stay local, with no tingling?',
        fix: 'Move off that spot or stop.',
      ),
      CoachingMistake(
        mistake: 'Rolling quickly.',
        question: 'Did you move slowly enough to relax?',
        fix: 'Take a few seconds for each pass.',
      ),
    ],
  ),
  'Table Incline Push-Up': Coaching(
    rep: 'lower your chest to the edge and push back up.',
    setup: [
      'Use only a heavy table that cannot tip or slide. Push it against a wall.',
      'Place your hands on the near edge, shoulder-width apart.',
      'Walk your feet back until your body is straight.',
    ],
    steps: [
      'Tighten your stomach and glutes.',
      'Lower your chest toward the edge.',
      'Push back until your arms are straight.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you push.',
    cues: ['Body straight', 'Table stays still'],
    mistakes: [
      CoachingMistake(
        mistake: 'The table moves or tips.',
        question: 'Did the table stay completely still?',
        fix: 'Stop. Use a kitchen counter or a wall instead.',
      ),
      CoachingMistake(
        mistake: 'The hips sag.',
        question: 'Did your body stay in one straight line?',
        fix: 'Squeeze your glutes.',
      ),
    ],
  ),
};
