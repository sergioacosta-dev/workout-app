import '../../domain/coaching.dart';

const gymCableCoaching = <String, Coaching>{
  'Seated Cable Row': Coaching(
    rep: 'pull the handle to your stomach and let it return.',
    setup: [
      'Set the pulley low and attach a close-grip handle.',
      'Sit with your feet braced and knees slightly bent.',
      'Bend at hips and knees to take the handle, then sit tall.',
    ],
    steps: [
      'Draw your shoulders back and down.',
      'Pull the handle to your stomach.',
      'Pause briefly.',
      'Let it return slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as it returns.',
    cues: ['Sit tall', 'Elbows close'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The body rocks back and forth.',
        question: 'Did your upper body stay mostly still?',
        fix: 'Use a lighter setting.',
      ),
      CoachingMistake(
        mistake: 'The back rounds to reach forward.',
        question: 'Did your back stay flat?',
        fix: 'Bend your knees a little more.',
      ),
    ],
  ),
  'Cable Chest Press': Coaching(
    rep: 'press the handles forward and bring them back.',
    setup: [
      'Set both pulleys at chest height. With one pulley, press one arm at a time and switch halfway.',
      'Take the handles, step forward and stagger your feet.',
      'Start with your hands beside your chest.',
    ],
    steps: [
      'Tighten your stomach.',
      'Press until your arms are straight.',
      'Return slowly to your chest.',
    ],
    breathing: 'Breathe out as you press. Breathe in as you return.',
    cues: ['Stay tall', 'Control the return'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'You lean your weight into it.',
        question: 'Did your body stay still?',
        fix: 'Use a lighter setting.',
      ),
      CoachingMistake(
        mistake: 'The hands drift far behind the chest.',
        question: 'Did your shoulders feel comfortable?',
        fix: 'Stop when your hands are beside your chest.',
      ),
    ],
  ),
  'Cable Chest Fly': Coaching(
    rep: 'bring your hands together and open back out.',
    setup: [
      'Use a two-pulley station with both pulleys at about chest height.',
      'Take one handle at a time and step slightly forward.',
      'Open your arms wide with elbows slightly bent.',
    ],
    steps: [
      'Bring your hands together in front of your chest.',
      'Pause briefly.',
      'Open slowly until you feel a gentle chest stretch.',
    ],
    breathing: 'Breathe out as you close. Breathe in as you open.',
    cues: ['Soft elbows', 'Hug a tree'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The arms open too far.',
        question: 'Did your shoulders feel comfortable?',
        fix: 'Stop when your hands are level with your chest.',
      ),
      CoachingMistake(
        mistake: 'It turns into a press.',
        question: 'Did your elbow bend stay the same?',
        fix: 'Use less weight and keep the arc wide.',
      ),
    ],
  ),
  'Cable Biceps Curl': Coaching(
    rep: 'curl the handle up and lower it.',
    setup: [
      'Set the pulley low and attach a bar or rope.',
      'Stand tall, close to the machine, elbows at your sides.',
    ],
    steps: [
      'Curl the handle toward your shoulders.',
      'Pause briefly.',
      'Lower it slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you curl. Breathe in as you lower.',
    cues: ['Elbows stay put', 'Slow on the way down'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'You lean back to pull.',
        question: 'Did your upper body stay still?',
        fix: 'Use a lighter setting.',
      ),
      CoachingMistake(
        mistake: 'The elbows drift forward.',
        question: 'Did your elbows stay at your sides?',
        fix: 'Move only your forearms.',
      ),
    ],
  ),
  'Cable Face Pull': Coaching(
    rep: 'pull the rope to your face and let it return.',
    setup: [
      'Attach a rope and set the pulley at about face height.',
      'Hold it with thumbs toward you and step back.',
      'Stagger your feet for balance.',
    ],
    steps: [
      'Pull the rope toward your forehead.',
      'Spread your hands apart as it comes in.',
      'Pause, then return slowly.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as you return.',
    cues: ['Elbows high', 'Pull apart'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'You lean far back.',
        question: 'Did you stand without falling back against the weight?',
        fix: 'Use a lighter setting.',
      ),
      CoachingMistake(
        mistake: 'The elbows drop to your ribs.',
        question: 'Did your elbows stay about shoulder height?',
        fix: 'Lead with your elbows.',
      ),
    ],
  ),
  'Cable Lateral Raise': Coaching(
    rep: 'raise your arm to the side and lower it.',
    setup: [
      'Set the pulley low with a single handle.',
      'Stand side-on and take the handle with your far hand.',
      'Keep a slight bend in your elbow.',
    ],
    steps: [
      'Raise your arm out to the side.',
      'Stop at shoulder height.',
      'Lower it slowly.',
    ],
    breathing: 'Breathe out as you raise. Breathe in as you lower.',
    cues: ['Lead with the elbow', 'Stop at shoulder'],
    startsWithLift: true,
    oneSided: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The shoulder shrugs up.',
        question: 'Did your shoulder stay down?',
        fix: 'Use a lighter setting.',
      ),
      CoachingMistake(
        mistake: 'The body leans to swing the arm.',
        question: 'Did your upper body stay still?',
        fix: 'Hold the machine frame with your free hand and slow down.',
      ),
    ],
  ),
  'Cable Pull-Through': Coaching(
    rep: 'hinge back and stand tall.',
    setup: [
      'Set the pulley low and attach a rope.',
      'Face away, hold the rope between your legs and walk forward a few steps.',
      'Stand tall with your feet wider than your hips.',
    ],
    steps: [
      'Push your hips back and let your hands pass between your legs.',
      'Keep your back flat.',
      'Drive your hips forward and squeeze your glutes.',
    ],
    breathing: 'Breathe in as you hinge. Breathe out as you stand.',
    cues: ['Hips do the work', 'Arms just hold'],
    mistakes: [
      CoachingMistake(
        mistake: 'It turns into a squat.',
        question: 'Did your hips go back more than your knees bent?',
        fix: 'Reach your hips back toward the machine.',
      ),
      CoachingMistake(
        mistake: 'You lean back at the top.',
        question: 'Did you finish standing straight?',
        fix: 'Stop when your hips are straight.',
      ),
    ],
  ),
  'Cable Glute Kickback': Coaching(
    rep: 'kick your leg back and bring it forward.',
    setup: [
      'Set the pulley low and fasten the ankle strap.',
      'Face the machine and hold the frame.',
      'Lean forward slightly with a soft standing knee.',
    ],
    steps: [
      'Tighten your stomach.',
      'Move your strapped leg back without arching.',
      'Squeeze, then return slowly.',
    ],
    breathing: 'Breathe out as you kick back. Breathe in as you return.',
    cues: ['No arching', 'Squeeze the glute'],
    startsWithLift: true,
    oneSided: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches to get the leg higher.',
        question: 'Did your lower back stay still?',
        fix: 'Make the movement smaller.',
      ),
      CoachingMistake(
        mistake: 'The hip twists open.',
        question: 'Did your hips stay facing the machine?',
        fix: 'Use a lighter setting.',
      ),
    ],
  ),
  'Cable Pallof Press': Coaching(
    rep: 'press the handle out and bring it back.',
    setup: [
      'Set the pulley at chest height with a single handle.',
      'Stand side-on, hold the handle at your chest and step away.',
      'Soften your knees. Start light.',
    ],
    steps: [
      'Tighten your stomach.',
      'Press the handle straight out.',
      'Hold briefly without turning.',
      'Bring it back to your chest.',
    ],
    breathing: 'Breathe out as you press. Breathe in as you return.',
    cues: ['Do not twist', 'Ribs down'],
    startsWithLift: true,
    oneSided: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The body turns toward the machine.',
        question: 'Did your chest stay facing forward?',
        fix: 'Use a lighter setting or stand closer.',
      ),
      CoachingMistake(
        mistake: 'The hips shift sideways.',
        question: 'Did your hips stay centered?',
        fix: 'Widen your stance.',
      ),
    ],
  ),
  'Kneeling Cable Crunch': Coaching(
    rep: 'crunch down and come back up.',
    setup: [
      'Set the pulley high and attach a rope.',
      'Kneel on a pad facing the machine.',
      'Hold the rope beside your head.',
    ],
    steps: [
      'Keep your hips still.',
      'Curl your ribs down toward your hips.',
      'Pause, then uncurl slowly.',
    ],
    breathing: 'Breathe out as you crunch. Breathe in as you return.',
    cues: ['Hips stay still', 'Curl the spine'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The hips drop back toward the heels.',
        question: 'Did your hips stay still?',
        fix: 'Lighten the setting and move only your upper body.',
      ),
      CoachingMistake(
        mistake: 'The arms pull the weight down.',
        question: 'Did your hands stay by your head?',
        fix: 'Hold the rope still and let your stomach work.',
      ),
    ],
  ),
  'Cable Wood Chop': Coaching(
    rep: 'pull the handle across to your hip and return it.',
    setup: [
      'Set the pulley high with a single handle.',
      'Stand side-on with your feet wider than your hips.',
      'Hold the handle with both hands. Start light.',
    ],
    steps: [
      'Tighten your stomach.',
      'Pull down and across toward your outside hip.',
      'Let your back foot pivot as you turn.',
      'Return slowly.',
    ],
    breathing: 'Breathe out as you chop. Breathe in as you return.',
    cues: ['Turn hips and chest', 'Control it back'],
    startsWithLift: true,
    oneSided: true,
    mistakes: [
      CoachingMistake(
        mistake: 'Only the lower back twists.',
        question: 'Did your hips and back foot turn too?',
        fix: 'Pivot your back foot and slow down.',
      ),
      CoachingMistake(
        mistake: 'The arms bend and yank.',
        question: 'Did your arms stay mostly straight?',
        fix: 'Use a lighter setting.',
      ),
    ],
  ),
};
