import '../../domain/coaching.dart';

const gymBarbellCoaching = <String, Coaching>{
  'Barbell Curl': Coaching(
    rep: 'curl the bar up and lower it.',
    setup: [
      'Stand tall with your feet hip-width apart.',
      'Hold the bar about shoulder-width apart, palms up, arms straight.',
      'Start with an empty or light bar.',
    ],
    steps: [
      'Keep your elbows by your sides.',
      'Curl the bar toward your shoulders.',
      'Pause briefly.',
      'Lower it slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you curl. Breathe in as you lower.',
    cues: ['Elbows stay put', 'No swinging'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The back leans away to lift the bar.',
        question: 'Did your upper body stay still?',
        fix: 'Use less weight.',
      ),
      CoachingMistake(
        mistake: 'The wrists bend backward.',
        question: 'Did your wrists stay straight?',
        fix: 'Lighten the bar, or switch to an EZ bar.',
      ),
    ],
  ),
  'Barbell Romanian Deadlift': Coaching(
    rep: 'hinge down and stand back up.',
    setup: [
      'In a rack, set the hooks at about mid-thigh height. Start light.',
      'Hold the bar just outside your legs and stand up to lift it off the hooks.',
      'Take a small step back, feet hip-width apart, knees slightly bent.',
    ],
    steps: [
      'Push your hips back and let the bar slide down your thighs.',
      'Stop when you feel a stretch behind your legs, or before your back rounds.',
      'Drive your hips forward to stand tall.',
      'After the last rep, step forward and lower the bar into the hooks.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you stand.',
    cues: ['Flat back', 'Bar close to legs'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat the whole way?',
        fix: 'Do not go as low and use less weight.',
      ),
      CoachingMistake(
        mistake: 'It turns into a squat.',
        question: 'Did your hips go back more than your knees bent?',
        fix: 'Keep your knees only slightly bent.',
      ),
    ],
  ),
  'Barbell Hip Thrust': Coaching(
    rep: 'lift your hips and lower the bar.',
    setup: [
      'Make sure the bench cannot slide.',
      'Sit with your upper back against the side of the bench and a pad on the bar.',
      'Roll the bar over your hips, bend your knees and plant your feet.',
    ],
    steps: [
      'Hold the bar steady with your hands.',
      'Press through your whole foot and lift your hips.',
      'Stop when level from shoulders to knees and squeeze.',
      'Lower with control.',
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
        mistake: 'The knees cave inward.',
        question: 'Did your knees stay in line with your feet?',
        fix: 'Push your knees out and use less weight.',
      ),
    ],
  ),
  'Barbell Front Squat': Coaching(
    rep: 'squat down and stand back up.',
    setup: [
      'Set the hooks at upper-chest height and the safety bars just below your lowest position.',
      'Rest the bar on the front of your shoulders with your elbows high.',
      'Stand up, step back and set your feet shoulder-width apart.',
      'Practice with the empty bar first.',
    ],
    steps: [
      'Take a breath and tighten your stomach.',
      'Sit down between your knees with your chest tall.',
      'Drive through your whole foot to stand.',
      'After the last rep, walk forward until the bar is in the hooks.',
    ],
    breathing: 'Breathe in before you lower. Breathe out as you stand.',
    cues: ['Elbows high', 'Chest tall'],
    mistakes: [
      CoachingMistake(
        mistake: 'The elbows drop and the bar rolls forward.',
        question: 'Did your elbows stay high?',
        fix:
            'Lift your elbows and use less weight. Never catch a falling bar with your wrists.',
      ),
      CoachingMistake(
        mistake: 'The heels lift.',
        question: 'Did your heels stay down?',
        fix: 'Do not go as low.',
      ),
    ],
  ),
  'Barbell Good Morning': Coaching(
    rep: 'hinge forward and stand back up.',
    setup: [
      'Set the safety bars just below the bar height of your lowest position.',
      'Rest the bar on your upper back muscles, not your neck.',
      'Step back with your knees slightly bent. Start with the empty bar.',
    ],
    steps: [
      'Tighten your stomach.',
      'Push your hips back and tip your chest forward.',
      'Stop before your back rounds.',
      'Drive your hips forward to stand.',
    ],
    breathing: 'Breathe in as you hinge. Breathe out as you stand.',
    cues: ['Flat back', 'Hips go back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat the whole way?',
        fix: 'Stop higher and use less weight.',
      ),
      CoachingMistake(
        mistake: 'The weight is too heavy to control.',
        question: 'Could you pause at any point?',
        fix: 'Go back to the empty bar.',
      ),
    ],
  ),
  'Barbell Reverse Lunge': Coaching(
    rep: 'step back, lower, and return to standing. Each side counts as 1 rep.',
    setup: [
      'Set the safety bars just below your lowest position.',
      'Rest the bar on your upper back muscles, not your neck.',
      'Step back from the hooks with room behind you.',
    ],
    steps: [
      'Step one foot back.',
      'Lower until your back knee is just above the floor.',
      'Press through your front foot to return.',
      'Alternate legs.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you stand.',
    cues: ['Chest tall', 'Front heel down'],
    mistakes: [
      CoachingMistake(
        mistake: 'You wobble from side to side.',
        question: 'Did you stay balanced on every rep?',
        fix: 'Keep your feet hip-width apart and use less weight.',
      ),
      CoachingMistake(
        mistake: 'The front knee caves inward.',
        question: 'Did your front knee stay in line with your toes?',
        fix: 'Slow down and push the knee out.',
      ),
    ],
  ),
  'Close-Grip Bench Press': Coaching(
    rep: 'lower the bar to your chest and press it up.',
    setup: [
      'Set the safety bars just below chest height when you lie down.',
      'Lie with your eyes under the bar, feet flat.',
      'Grip about shoulder-width apart with thumbs around the bar.',
      'No safety bars? Use a spotter.',
    ],
    steps: [
      'Lift the bar off the hooks and hold it over your shoulders.',
      'Lower it to your lower chest with your elbows close.',
      'Press up until your arms are straight.',
      'After the last rep, move the bar back into the hooks.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you press.',
    cues: ['Elbows close', 'Thumbs around the bar'],
    mistakes: [
      CoachingMistake(
        mistake: 'The grip is very narrow and the wrists hurt.',
        question: 'Did your wrists feel comfortable?',
        fix: 'Move your hands out to shoulder-width.',
      ),
      CoachingMistake(
        mistake: 'The bar bounces off the chest.',
        question: 'Did you touch your chest softly each rep?',
        fix: 'Lower more slowly.',
      ),
    ],
  ),
  'Incline Barbell Press': Coaching(
    rep: 'lower the bar to your upper chest and press it up.',
    setup: [
      'Set the bench to a low incline, about 30 degrees.',
      'Set the safety bars just below your chest, or use a spotter.',
      'Lie back and grip a little wider than your shoulders, thumbs around the bar.',
    ],
    steps: [
      'Lift the bar off the hooks and hold it over your shoulders.',
      'Lower it with control to your upper chest.',
      'Press up until your arms are straight.',
      'After the last rep, move the bar back into the hooks.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you press.',
    cues: ['Thumbs around the bar', 'Feet stay planted'],
    mistakes: [
      CoachingMistake(
        mistake: 'The bench is set very steep.',
        question: 'Did you feel it mostly in your upper chest?',
        fix: 'Lower the incline one notch.',
      ),
      CoachingMistake(
        mistake: 'The bar bounces off the chest.',
        question: 'Did you touch your chest softly each rep?',
        fix: 'Lower more slowly.',
      ),
    ],
  ),
  'Barbell Hang Power Clean': Coaching(
    rep: 'drive the bar to your shoulders, stand, and lower it to your thighs.',
    setup: [
      'Learn this move from a coach with a light bar or a pipe.',
      'Use a clear area, ideally with bumper plates.',
      'Stand holding the bar at your thighs, grip just outside your legs.',
    ],
    steps: [
      'Hinge slightly with a flat back.',
      'Snap your hips forward and shrug.',
      'Pull yourself under and catch the bar on your shoulders with soft knees.',
      'Stand tall, then lower the bar to your thighs.',
    ],
    breathing:
        'Breathe in and brace before each pull. Breathe out after the catch.',
    cues: ['Hips, then arms', 'Elbows fast'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The arms curl the bar up.',
        question: 'Did your hips do the lifting?',
        fix: 'Drop the weight and practice the hip snap.',
      ),
      CoachingMistake(
        mistake: 'The wrists take the catch.',
        question: 'Did the bar land on your shoulders?',
        fix: 'Whip your elbows forward faster and use a lighter bar.',
      ),
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat?',
        fix: 'Hinge less and lighten the bar.',
      ),
    ],
  ),
  'Dip Support Hold': Coaching(
    setup: [
      'Check that the station is steady.',
      'Hold the bars and step or hop up to straight arms.',
    ],
    steps: [
      'Press your shoulders down, away from your ears.',
      'Keep your arms straight and body still.',
      'Step down gently when the time is up or your shoulders tire.',
    ],
    breathing: 'Breathe slowly and steadily.',
    cues: ['Shoulders down', 'Arms straight'],
    mistakes: [
      CoachingMistake(
        mistake: 'The shoulders sink up toward the ears.',
        question: 'Did your shoulders stay down?',
        fix: 'Rest and hold for less time, or keep one foot on a step.',
      ),
      CoachingMistake(
        mistake: 'The body swings.',
        question: 'Did you stay still?',
        fix: 'Tighten your stomach and cross your ankles.',
      ),
    ],
  ),
  'Dip Station Knee Raise': Coaching(
    rep: 'bring your knees up and lower them.',
    setup: [
      'Support yourself on the arm pads or bars of the station.',
      'Press your shoulders down and let your legs hang.',
    ],
    steps: [
      'Tighten your stomach.',
      'Lift your knees toward your chest.',
      'Pause briefly.',
      'Lower them slowly.',
    ],
    breathing: 'Breathe out as you lift. Breathe in as you lower.',
    cues: ['No swinging', 'Shoulders down'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The legs swing to build momentum.',
        question: 'Did you start each rep from stillness?',
        fix: 'Pause at the bottom before the next rep.',
      ),
      CoachingMistake(
        mistake: 'The shoulders sink toward the ears.',
        question: 'Did your shoulders stay down?',
        fix: 'Rest, then do fewer reps.',
      ),
    ],
  ),
  'Parallel Bar Dip': Coaching(
    rep: 'lower yourself and press back up.',
    setup: [
      'Check that the station is steady.',
      'Support yourself with straight arms and shoulders down.',
    ],
    steps: [
      'Lean forward slightly.',
      'Lower until your elbows bend about 90 degrees.',
      'Press up until your arms are straight.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you press.',
    cues: ['Shoulders down', 'Stop at 90 degrees'],
    mistakes: [
      CoachingMistake(
        mistake: 'You drop too deep.',
        question: 'Did your shoulders feel comfortable at the bottom?',
        fix: 'Stop higher.',
      ),
      CoachingMistake(
        mistake: 'The shoulders shrug up.',
        question: 'Did your shoulders stay away from your ears?',
        fix: 'Do a support hold or the assisted machine first.',
      ),
    ],
  ),
  'Back Extension Bench Raise': Coaching(
    rep: 'lower your upper body and raise it until straight.',
    setup: [
      'Set the pad just below your hip bones so you can bend at the hips.',
      'Lock your feet in place.',
      'Cross your arms on your chest and start with a straight body.',
    ],
    steps: [
      'Hinge forward at the hips with a flat back.',
      'Stop when your hamstrings feel stretched.',
      'Squeeze your glutes and rise until your body is straight.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you rise.',
    cues: ['Stop at straight', 'Move from the hips'],
    mistakes: [
      CoachingMistake(
        mistake: 'You swing up past straight.',
        question: 'Did you stop when your body was straight?',
        fix: 'Move slowly and stop level.',
      ),
      CoachingMistake(
        mistake: 'The pad is too high and the back curls.',
        question: 'Did you bend at your hips?',
        fix: 'Lower the pad one notch.',
      ),
    ],
  ),
};
