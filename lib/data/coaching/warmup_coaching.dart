import '../../domain/coaching.dart';

const warmupCoaching = <String, Coaching>{
  'Arm Circles': Coaching(
    setup: [
      'Stand tall with your feet hip-width apart.',
      'Raise your straight arms out to the sides at shoulder height or lower.',
    ],
    steps: [
      'Draw small, slow circles with your arms.',
      'Make the circles gradually larger.',
      'Reverse direction halfway through.',
    ],
    breathing: 'Breathe normally.',
    cues: ['Shoulders down', 'Slow circles'],
    mistakes: [
      CoachingMistake(
        mistake: 'Shoulders creep up toward the ears.',
        question: 'Did your shoulders stay relaxed and down?',
        fix: 'Lower your arms a little and let your shoulders drop.',
      ),
      CoachingMistake(
        mistake: 'The arms swing fast.',
        question: 'Did the circles stay slow and controlled?',
        fix: 'Halve your speed and lead from your shoulders.',
      ),
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your ribs stay stacked over your hips?',
        fix: 'Tighten your stomach slightly and soften your knees.',
      ),
    ],
  ),
  'Jumping Jack': Coaching(
    setup: [
      'Stand tall with feet together and arms by your sides.',
      'Clear space to your sides and above.',
    ],
    steps: [
      'Hop your feet apart as you raise your arms overhead.',
      'Hop back to the start.',
      'Keep a steady rhythm.',
    ],
    breathing: 'Breathe in a steady rhythm.',
    cues: ['Land softly', 'Knees soft'],
    mistakes: [
      CoachingMistake(
        mistake: 'Landings are heavy.',
        question: 'Did you land quietly?',
        fix: 'Step one foot out at a time instead.',
      ),
      CoachingMistake(
        mistake: 'The knees cave inward.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Make your jump narrower.',
      ),
    ],
  ),
  'Leg Swings': Coaching(
    setup: [
      'Stand side-on to a wall and hold it for balance.',
      'Shift your weight onto the leg nearer the wall.',
    ],
    steps: [
      'Swing your free leg gently forward.',
      'Let it swing back.',
      'Increase the range only as it feels comfortable.',
    ],
    breathing: 'Breathe normally.',
    cues: ['Stay tall', 'Controlled swings'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back arches or rounds with each swing.',
        question: 'Did your torso stay still?',
        fix: 'Make the swings smaller.',
      ),
      CoachingMistake(
        mistake: 'The leg is flung to full range.',
        question: 'Did the swings stay smooth and controlled?',
        fix: 'Slow down and start small.',
      ),
    ],
    oneSided: true,
  ),
  'Hip Circles': Coaching(
    setup: [
      'Stand with feet about shoulder-width apart, knees soft.',
      'Place your hands on your hips.',
    ],
    steps: [
      'Circle your hips slowly in one direction.',
      'Make the circle larger only as comfortable.',
      'Reverse halfway through.',
    ],
    breathing: 'Breathe normally.',
    cues: ['Slow circles', 'Soft knees'],
    mistakes: [
      CoachingMistake(
        mistake: 'Only the upper body moves.',
        question: 'Did your hips make the circle?',
        fix: 'Keep your head fairly still and move your pelvis.',
      ),
      CoachingMistake(
        mistake: 'The lower back pinches.',
        question: 'Did your lower back feel comfortable?',
        fix: 'Make the circles smaller. Stop if it hurts.',
      ),
    ],
  ),
  'Inchworm': Coaching(
    setup: ['Stand with feet hip-width apart.', 'Clear space in front of you.'],
    steps: [
      'Fold forward with soft knees and put your hands down.',
      'Walk your hands out to a plank.',
      'Walk your feet toward your hands and stand up slowly.',
    ],
    breathing: 'Breathe steadily.',
    cues: ['Soft knees', 'Strong plank'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips sag in the plank.',
        question: 'Did your body stay straight in the plank?',
        fix: 'Stop your hands under your shoulders and brace your stomach.',
      ),
      CoachingMistake(
        mistake: 'You force straight legs.',
        question: 'Did your legs and back feel comfortable?',
        fix: 'Bend your knees as much as you need.',
      ),
      CoachingMistake(
        mistake: 'You stand up too fast and feel dizzy.',
        question: 'Did you rise slowly and feel steady?',
        fix: 'Take your time coming up, and pause if you feel dizzy.',
      ),
    ],
  ),
  'Cat-Cow': Coaching(
    setup: [
      'Kneel on all fours with hands under shoulders and knees under hips.',
      'Start with a flat back.',
    ],
    steps: [
      'Breathe in as you let your belly lower and chest lift.',
      'Breathe out as you round your back.',
      'Flow slowly between the two.',
    ],
    breathing: 'Breathe in to arch. Breathe out to round.',
    cues: ['Move with your breath', 'Gentle range'],
    mistakes: [
      CoachingMistake(
        mistake: 'You rush.',
        question: 'Did you move at the pace of your breath?',
        fix: 'Take one full breath for each shape.',
      ),
      CoachingMistake(
        mistake: 'The neck bends sharply.',
        question: 'Did your neck follow gently with your back?',
        fix: 'Keep your head movement small.',
      ),
    ],
  ),
  'World\'s Greatest Stretch': Coaching(
    setup: [
      'Start standing with clear space in front of you.',
      'Have a cushion ready for your back knee if you like.',
    ],
    steps: [
      'Step into a long lunge and place both hands inside your front foot.',
      'Rotate the arm nearer that foot toward the ceiling.',
      'Bring it down, then reach up again slowly.',
    ],
    breathing: 'Breathe out as you rotate. Breathe in as you return.',
    cues: ['Front heel down', 'Turn from your chest'],
    mistakes: [
      CoachingMistake(
        mistake: 'The front knee falls inward.',
        question: 'Did your front knee stay over your foot?',
        fix: 'Widen your front foot a little.',
      ),
      CoachingMistake(
        mistake: 'You force the twist.',
        question: 'Did the stretch stay gentle?',
        fix: 'Reach only as far as comfortable, with your back knee down.',
      ),
    ],
    oneSided: true,
  ),
};
