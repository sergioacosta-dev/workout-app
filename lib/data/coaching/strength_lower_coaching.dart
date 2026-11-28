import '../../domain/coaching.dart';

const strengthLowerCoaching = <String, Coaching>{
  'Bodyweight Squat': Coaching(
    rep: 'squat down and stand back up.',
    setup: [
      'Stand with your feet about shoulder-width apart, toes slightly out.',
      'Hold your arms in front of you for balance.',
    ],
    steps: [
      'Bend your hips and knees to sit down.',
      'Go toward thighs parallel, only as far as your heels stay down and back stays flat.',
      'Push through your whole foot to stand.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you stand.',
    cues: ['Whole foot down', 'Knees follow toes'],
    mistakes: [
      CoachingMistake(
        mistake: 'Heels lift.',
        question: 'Did your heels stay down?',
        fix: 'Widen your stance a little and squat less deep.',
      ),
      CoachingMistake(
        mistake: 'Knees cave inward.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Push your knees outward as you move.',
      ),
      CoachingMistake(
        mistake: 'The back rounds at the bottom.',
        question: 'Did your back stay flat?',
        fix: 'Stop just above the point where it rounds.',
      ),
    ],
  ),
  'Lunge': Coaching(
    rep: 'step forward, lower, and push back to standing. Each side counts as 1 rep.',
    setup: [
      'Stand tall with your feet hip-width apart.',
      'Make sure the floor ahead is clear.',
    ],
    steps: [
      'Step forward and lower your back knee toward the floor.',
      'Stop just above the floor or as low as is comfortable.',
      'Push off your front foot to return, then switch legs.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you return.',
    cues: ['Chest up', 'Step wide enough'],
    mistakes: [
      CoachingMistake(
        mistake: 'The front knee caves inward.',
        question: 'Did your front knee stay in line with your toes?',
        fix: 'Keep your feet hip-width apart as you step.',
      ),
      CoachingMistake(
        mistake: 'You wobble as if on a tightrope.',
        question: 'Did you stay balanced?',
        fix: 'Step slightly wider and take a shorter step.',
      ),
      CoachingMistake(
        mistake: 'The back knee bangs the floor.',
        question: 'Did your back knee stop gently?',
        fix: 'Lower slowly and stop higher.',
      ),
    ],
  ),
  'Glute Bridge': Coaching(
    rep: 'lift your hips and lower them.',
    setup: [
      'Lie on your back with your knees bent and feet flat, hip-width apart.',
      'Rest your arms by your sides.',
    ],
    steps: [
      'Push through your feet and lift your hips until knees, hips and shoulders line up.',
      'Squeeze your glutes and pause.',
      'Lower slowly.',
    ],
    breathing: 'Breathe out as you lift. Breathe in as you lower.',
    cues: ['Squeeze glutes', 'Ribs down'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches at the top.',
        question: 'Did your ribs stay down?',
        fix: 'Lift a little lower and tuck your hips.',
      ),
      CoachingMistake(
        mistake: 'The knees fall in or out.',
        question: 'Did your knees stay over your feet?',
        fix: 'Keep your feet and knees hip-width apart.',
      ),
    ],
    startsWithLift: true,
  ),
  'Split Squat': Coaching(
    rep: 'lower your back knee and rise.',
    setup: [
      'Take a long step so one foot is forward and one is back, hip-width apart.',
      'Lift your back heel. Hold a wall if you need balance.',
    ],
    steps: [
      'Lower your back knee straight down toward the floor.',
      'Stop just above it or as low as is comfortable.',
      'Drive through your front heel to rise.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you rise.',
    cues: ['Straight down', 'Chest up'],
    mistakes: [
      CoachingMistake(
        mistake: 'The front knee caves inward.',
        question: 'Did your front knee stay in line with your toes?',
        fix: 'Widen your stance slightly.',
      ),
      CoachingMistake(
        mistake: 'The body rocks forward and back.',
        question: 'Did you move straight up and down?',
        fix: 'Check your stance is long enough and move slowly.',
      ),
    ],
    oneSided: true,
  ),
  'Pistol Squat': Coaching(
    rep: 'squat down on one leg and stand back up.',
    setup: [
      'Stand on one leg next to a sturdy support you can hold.',
      'Reach your other leg forward.',
    ],
    steps: [
      'Sit back and down on the standing leg, holding the support as needed.',
      'Go only as low as you can control.',
      'Push through your whole foot to stand.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you stand.',
    cues: ['Use the support', 'Control every inch'],
    mistakes: [
      CoachingMistake(
        mistake: 'You drop into the bottom.',
        question: 'Did you control the whole way down?',
        fix: 'Hold the support more firmly and stop higher.',
      ),
      CoachingMistake(
        mistake: 'The knee caves inward.',
        question: 'Did your knee stay in line with your toes?',
        fix: 'Reduce the depth until you can keep it steady.',
      ),
      CoachingMistake(
        mistake: 'The heel lifts.',
        question: 'Did your heel stay down?',
        fix: 'Squat less deep.',
      ),
    ],
    oneSided: true,
  ),
  'Single-Leg Glute Bridge': Coaching(
    rep: 'lift your hips and lower them.',
    setup: [
      'Lie on your back with one foot flat and the knee bent.',
      'Extend the other leg straight.',
    ],
    steps: [
      'Push through your planted foot to lift your hips.',
      'Pause with your hips level.',
      'Lower slowly.',
    ],
    breathing: 'Breathe out as you lift. Breathe in as you lower.',
    cues: ['Hips level', 'Squeeze glute'],
    mistakes: [
      CoachingMistake(
        mistake: 'One hip drops.',
        question: 'Did your hips stay level?',
        fix: 'Lift lower, or practice with both feet down.',
      ),
      CoachingMistake(
        mistake: 'The back of the thigh cramps.',
        question: 'Did your thigh stay free of cramping?',
        fix: 'Move your foot closer to your hips and squeeze your glute first.',
      ),
    ],
    oneSided: true,
    startsWithLift: true,
  ),
  'Reverse Lunge': Coaching(
    rep: 'step back, lower, and return to standing. Each side counts as 1 rep.',
    setup: [
      'Stand tall with your feet hip-width apart.',
      'Make sure the floor behind you is clear.',
    ],
    steps: [
      'Step back and lower your back knee toward the floor.',
      'Stop just above it.',
      'Drive through your front foot to stand, then switch legs.',
    ],
    breathing: 'Breathe in as you step back. Breathe out as you stand.',
    cues: ['Push through front foot', 'Chest up'],
    mistakes: [
      CoachingMistake(
        mistake: 'The front knee caves inward.',
        question: 'Did your front knee stay in line with your toes?',
        fix: 'Step back keeping your feet hip-width apart.',
      ),
      CoachingMistake(
        mistake: 'You push off the back foot to stand.',
        question: 'Did your front leg do most of the work?',
        fix:
            'Lean slightly forward from the hips and drive through your front heel.',
      ),
    ],
  ),
  'Lateral Lunge': Coaching(
    rep: 'step to one side, sit back, and return. Each side counts as 1 rep.',
    setup: [
      'Stand tall with your feet together or hip-width apart.',
      'Clear space to both sides.',
    ],
    steps: [
      'Step wide to one side and sit your hips back over that leg.',
      'Keep the other leg straight with both feet flat.',
      'Push off to return, then switch sides.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you push back.',
    cues: ['Hips back', 'Both feet flat'],
    mistakes: [
      CoachingMistake(
        mistake: 'The bent knee caves inward.',
        question: 'Did your bent knee stay in line with your toes?',
        fix: 'Step less wide and push the knee outward.',
      ),
      CoachingMistake(
        mistake: 'The heel of the bent leg lifts.',
        question: 'Did your heels stay down?',
        fix: 'Sit back more and go less deep.',
      ),
    ],
  ),
  'Cossack Squat': Coaching(
    rep: 'shift down to one side and rise. Each side counts as 1 rep.',
    setup: [
      'Take a very wide stance with toes slightly out.',
      'Hold your arms forward for balance, or hold a support.',
    ],
    steps: [
      'Shift into a deep squat on one side while the other leg stays straight.',
      'Let the straight leg\'s toes turn up if comfortable.',
      'Rise and shift to the other side.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you rise.',
    cues: ['Go as deep as you control', 'Chest up'],
    mistakes: [
      CoachingMistake(
        mistake: 'The squatting knee caves inward.',
        question: 'Did your knee stay in line with your toes?',
        fix: 'Go less deep and push the knee outward.',
      ),
      CoachingMistake(
        mistake: 'You force the depth and feel strain in the groin.',
        question: 'Did your inner thighs feel comfortable?',
        fix: 'Stay higher. Stop if it hurts.',
      ),
    ],
  ),
  'Sumo Squat': Coaching(
    rep: 'squat down and stand back up.',
    setup: [
      'Stand with your feet wider than your shoulders.',
      'Turn your toes out comfortably.',
    ],
    steps: [
      'Bend your knees and sit down between your feet.',
      'Go as low as you can with your chest up.',
      'Push through your whole foot to stand.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you stand.',
    cues: ['Knees over toes', 'Chest up'],
    mistakes: [
      CoachingMistake(
        mistake: 'The knees cave inward.',
        question: 'Did your knees follow your toes?',
        fix: 'Push your knees out, or turn your toes out a little less.',
      ),
      CoachingMistake(
        mistake: 'The chest drops.',
        question: 'Did your chest stay up?',
        fix: 'Squat less deep and look straight ahead.',
      ),
    ],
  ),
  'Calf Raise': Coaching(
    rep: 'rise onto your toes and lower your heels.',
    setup: [
      'Stand tall with your feet hip-width apart.',
      'Touch a wall or chair for balance.',
    ],
    steps: [
      'Rise onto the balls of your feet as high as you comfortably can.',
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
        mistake: 'You bounce.',
        question: 'Did you pause at the top and lower slowly?',
        fix: 'Count three seconds down.',
      ),
    ],
    startsWithLift: true,
  ),
  'Good Morning': Coaching(
    rep: 'hinge forward and stand back up.',
    setup: [
      'Stand with your feet hip-width apart and knees slightly bent.',
      'Place your hands behind your head without pulling on it.',
    ],
    steps: [
      'Push your hips back and tip your chest forward.',
      'Stop when your hamstrings stretch or your back would round.',
      'Drive your hips forward to stand.',
    ],
    breathing: 'Breathe in as you hinge. Breathe out as you stand.',
    cues: ['Hips back', 'Flat back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat?',
        fix: 'Hinge less far.',
      ),
      CoachingMistake(
        mistake: 'The hands pull the neck forward.',
        question: 'Did your neck stay relaxed?',
        fix: 'Cross your arms on your chest instead.',
      ),
      CoachingMistake(
        mistake: 'The knees bend into a squat.',
        question: 'Did your knee bend stay small?',
        fix: 'Move your hips backward rather than down.',
      ),
    ],
  ),
  'Glute Bridge March': Coaching(
    rep: 'lift one foot and set it down. Each side counts as 1 rep.',
    setup: [
      'Lie on your back with your knees bent and feet flat.',
      'Lift your hips into a bridge.',
    ],
    steps: [
      'Lift one foot a few inches while your hips stay level.',
      'Set it down quietly.',
      'Alternate feet at a steady pace.',
    ],
    breathing: 'Breathe steadily.',
    cues: ['Hips level and high', 'Slow march'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips rock or drop.',
        question: 'Did your hips stay level?',
        fix: 'Lift your foot less high and move more slowly.',
      ),
      CoachingMistake(
        mistake: 'The lower back takes over.',
        question: 'Did your lower back feel comfortable?',
        fix: 'Squeeze your glutes, and rest your hips down if needed.',
      ),
    ],
    timerOnly: true,
  ),
  'Single-Leg Romanian Deadlift': Coaching(
    rep: 'hinge forward and stand back up.',
    setup: [
      'Stand on one leg with that knee slightly bent.',
      'Stand near a wall you can touch for balance.',
    ],
    steps: [
      'Hinge forward as your free leg reaches straight back.',
      'Stop when your back would round or hips would turn.',
      'Push your hips forward to stand tall.',
    ],
    breathing: 'Breathe in as you hinge. Breathe out as you stand.',
    cues: ['Hips square', 'Flat back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips open to the side.',
        question: 'Did your hips stay facing the floor?',
        fix: 'Point your back toes down and hinge less far.',
      ),
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat?',
        fix: 'Hinge only as far as it stays flat.',
      ),
    ],
    oneSided: true,
  ),
  'Single-Leg Calf Raise': Coaching(
    rep: 'rise onto your toes and lower your heels.',
    setup: [
      'Stand on one foot with the other tucked behind.',
      'Rest a hand on a wall for balance.',
    ],
    steps: [
      'Rise onto the ball of your foot.',
      'Pause at the top.',
      'Lower your heel slowly.',
    ],
    breathing: 'Breathe out as you rise. Breathe in as you lower.',
    cues: ['Rise straight up', 'Lower slowly'],
    mistakes: [
      CoachingMistake(
        mistake: 'The ankle rolls outward.',
        question: 'Did your weight stay over your big and second toes?',
        fix: 'Press through the ball of your big toe.',
      ),
      CoachingMistake(
        mistake: 'You push hard off the wall.',
        question: 'Did you use the wall only for balance?',
        fix: 'Practice with both feet first.',
      ),
    ],
    oneSided: true,
    startsWithLift: true,
  ),
  'Side-Lying Inner Thigh Raise': Coaching(
    rep: 'lift your leg and lower it.',
    setup: [
      'Lie on your side with your bottom leg straight.',
      'Bend the top leg and plant that foot on the floor in front of you.',
    ],
    steps: [
      'Lift your straight bottom leg a few inches.',
      'Pause.',
      'Lower it slowly.',
    ],
    breathing: 'Breathe out as you lift. Breathe in as you lower.',
    cues: ['Leg straight', 'Small lift'],
    mistakes: [
      CoachingMistake(
        mistake: 'The body rolls backward.',
        question: 'Did your hips stay stacked and facing forward?',
        fix: 'Lift lower and rest your top hand on the floor.',
      ),
      CoachingMistake(
        mistake: 'The leg is swung up.',
        question: 'Did you lift and lower smoothly?',
        fix: 'Slow down and lift less high.',
      ),
    ],
    oneSided: true,
    startsWithLift: true,
  ),
  'Side-Lying Leg Raise': Coaching(
    rep: 'lift your leg and lower it.',
    setup: [
      'Lie on your side with your legs straight and stacked.',
      'Rest your head on your arm or a cushion.',
    ],
    steps: [
      'Lift your top leg toward the ceiling, slightly behind your body line.',
      'Pause without rolling back.',
      'Lower it slowly.',
    ],
    breathing: 'Breathe out as you lift. Breathe in as you lower.',
    cues: ['Hips stacked', 'Toes forward'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips roll backward.',
        question: 'Did your hips stay stacked?',
        fix: 'Lift lower and keep your toes pointing forward.',
      ),
      CoachingMistake(
        mistake: 'The leg drifts forward.',
        question: 'Did your leg stay in line with or just behind your body?',
        fix: 'Move your heel slightly back before you lift.',
      ),
    ],
    oneSided: true,
    startsWithLift: true,
  ),
};
