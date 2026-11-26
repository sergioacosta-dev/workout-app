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
  'Shoulder Rolls': Coaching(
    setup: ['Stand or sit tall.', 'Let your arms hang relaxed.'],
    steps: [
      'Lift your shoulders toward your ears.',
      'Roll them back and down in a slow circle.',
      'Reverse direction halfway through.',
    ],
    breathing: 'Breathe normally.',
    cues: ['Slow circles', 'Arms relaxed'],
    mistakes: [
      CoachingMistake(
        mistake: 'The head pokes forward.',
        question: 'Did your head stay over your shoulders?',
        fix: 'Draw your chin gently back.',
      ),
      CoachingMistake(
        mistake: 'The circles are rushed.',
        question: 'Did you move slowly and smoothly?',
        fix: 'Take a full breath for each circle.',
      ),
    ],
  ),
  'Torso Rotations': Coaching(
    setup: [
      'Stand with your feet about shoulder-width apart, knees soft.',
      'Clear space around your arms.',
    ],
    steps: [
      'Turn your upper body gently to one side.',
      'Swing back through the center to the other side.',
      'Let your arms follow loosely.',
    ],
    breathing: 'Breathe in a steady rhythm.',
    cues: ['Soft knees', 'Easy swing'],
    mistakes: [
      CoachingMistake(
        mistake: 'The knees twist hard.',
        question: 'Did your knees stay comfortable?',
        fix: 'Let your back foot pivot and turn less far.',
      ),
      CoachingMistake(
        mistake: 'You fling your arms for more range.',
        question: 'Did the movement stay easy and controlled?',
        fix: 'Slow down and make it smaller.',
      ),
    ],
  ),
  'Ankle Circles': Coaching(
    setup: [
      'Stand near a wall and hold it for balance.',
      'Lift one foot just off the floor.',
    ],
    steps: [
      'Draw slow circles with that ankle.',
      'Make them as large as is comfortable.',
      'Reverse direction halfway through.',
    ],
    breathing: 'Breathe normally.',
    cues: ['Move the ankle only', 'Slow circles'],
    mistakes: [
      CoachingMistake(
        mistake: 'The whole leg moves.',
        question: 'Did the circle come from your ankle?',
        fix: 'Keep your knee still.',
      ),
      CoachingMistake(
        mistake: 'You wobble.',
        question: 'Did you stay balanced?',
        fix: 'Hold the wall more firmly, or sit down.',
      ),
    ],
    oneSided: true,
  ),
  'Wrist Circles': Coaching(
    setup: [
      'Sit or stand tall.',
      'Hold your hands in front of you with elbows bent.',
    ],
    steps: [
      'Circle your wrists slowly.',
      'Make the circles as large as is comfortable.',
      'Reverse direction halfway through.',
    ],
    breathing: 'Breathe normally.',
    cues: ['Slow circles', 'Loose hands'],
    mistakes: [
      CoachingMistake(
        mistake: 'The arms do the circling.',
        question: 'Did the movement come from your wrists?',
        fix: 'Rest your elbows against your sides.',
      ),
      CoachingMistake(
        mistake: 'The wrists click with pain.',
        question: 'Did your wrists feel comfortable?',
        fix: 'Make the circles smaller. Stop if it hurts.',
      ),
    ],
  ),
  'Walking Knee Hugs': Coaching(
    setup: ['Clear a short walking path.', 'Stand tall.'],
    steps: [
      'Lift one knee and hug it gently toward your chest.',
      'Stand tall for a moment, then step forward.',
      'Repeat with the other leg.',
    ],
    breathing: 'Breathe in as you step. Breathe out as you hug.',
    cues: ['Stand tall', 'Gentle hug'],
    mistakes: [
      CoachingMistake(
        mistake: 'You round over to meet the knee.',
        question: 'Did your chest stay tall?',
        fix: 'Bring the knee only as high as you can while upright.',
      ),
      CoachingMistake(
        mistake: 'You lose your balance.',
        question: 'Did you stay steady?',
        fix: 'Walk beside a wall, or stay in one spot.',
      ),
    ],
  ),
  'Scapular Push-Up': Coaching(
    setup: [
      'Start in a plank with straight arms and hands under your shoulders.',
      'Drop to your knees if that is more comfortable.',
    ],
    steps: [
      'Let your chest sink as your shoulder blades come together.',
      'Push the floor away so they move apart.',
      'Keep your elbows straight throughout.',
    ],
    breathing: 'Breathe in as you sink. Breathe out as you push.',
    cues: ['Elbows straight', 'Small movement'],
    mistakes: [
      CoachingMistake(
        mistake: 'The elbows bend.',
        question: 'Did your arms stay straight?',
        fix: 'Make the movement smaller.',
      ),
      CoachingMistake(
        mistake: 'The hips sag.',
        question: 'Did your body stay in a straight line?',
        fix: 'Tighten your stomach, or do it from your knees.',
      ),
    ],
  ),
};
