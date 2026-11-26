import '../../domain/coaching.dart';

const cardioCoaching = <String, Coaching>{
  'High Knees': Coaching(
    setup: [
      'Stand tall with your feet hip-width apart in a clear space.',
      'Bend your arms at your sides, ready to pump.',
    ],
    steps: [
      'Run in place, lifting one knee at a time toward hip height.',
      'Swing the opposite arm forward with each knee.',
      'Land softly on the balls of your feet.',
    ],
    breathing: 'Breathe in a steady rhythm. Slow down if you cannot.',
    cues: ['Stay tall', 'Land softly'],
    mistakes: [
      CoachingMistake(
        mistake: 'You lean back to lift the knees.',
        question: 'Did your chest stay over your hips?',
        fix: 'Lift your knees a little lower and stay upright.',
      ),
      CoachingMistake(
        mistake: 'Landings are loud and heavy.',
        question: 'Did you land quietly?',
        fix: 'Slow down and bend your knees slightly as you land.',
      ),
      CoachingMistake(
        mistake: 'The arms stop moving.',
        question: 'Did your arms keep pumping?',
        fix: 'Slow the pace until your arms and legs move together.',
      ),
    ],
  ),
  'Burpee': Coaching(
    setup: [
      'Stand with feet hip-width apart on a non-slip floor.',
      'Clear space around and above you.',
    ],
    steps: [
      'Squat, place your hands down and step or jump back to a plank.',
      'Do a push-up.',
      'Bring your feet back to your hands.',
      'Jump up with your arms overhead and land softly.',
    ],
    breathing: 'Breathe steadily. Do not hold your breath.',
    cues: ['Strong plank', 'Land softly'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips sag in the plank.',
        question: 'Did your body stay straight in the plank?',
        fix: 'Slow down and step back instead of jumping.',
      ),
      CoachingMistake(
        mistake: 'Landings are heavy.',
        question: 'Did you land quietly with soft knees?',
        fix: 'Stand up tall without the jump.',
      ),
      CoachingMistake(
        mistake: 'Form falls apart as you tire.',
        question: 'Did every rep stay controlled?',
        fix: 'Slow down or rest.',
      ),
    ],
  ),
  'Jump Squat': Coaching(
    setup: [
      'Stand with feet about shoulder-width apart on a non-slip floor.',
      'Clear space around and above you.',
    ],
    steps: [
      'Squat to a comfortable depth.',
      'Jump straight up.',
      'Land softly on the balls of your feet, then settle through your heels.',
    ],
    breathing: 'Breathe in as you squat. Breathe out as you jump.',
    cues: ['Land softly', 'Knees follow toes'],
    mistakes: [
      CoachingMistake(
        mistake: 'The knees cave on landing.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Jump lower, or squat without jumping.',
      ),
      CoachingMistake(
        mistake: 'You land stiff-legged or loudly.',
        question: 'Did you land quietly with bent knees?',
        fix: 'Make the jump smaller and reset after each one.',
      ),
    ],
  ),
  'Box Step-Up': Coaching(
    setup: [
      'Choose a stable, non-slip surface that cannot tip.',
      'Stand facing it.',
    ],
    steps: [
      'Place your whole foot on top.',
      'Push through it to stand tall.',
      'Step down with control and keep a steady rhythm.',
    ],
    breathing: 'Breathe in a steady rhythm.',
    cues: ['Whole foot on top', 'Stand tall'],
    mistakes: [
      CoachingMistake(
        mistake: 'The heel hangs off the edge.',
        question: 'Was your whole foot on the surface?',
        fix: 'Slow down and place your foot fully.',
      ),
      CoachingMistake(
        mistake: 'The knee caves inward.',
        question: 'Did your knee stay in line with your toes?',
        fix: 'Use a lower step.',
      ),
    ],
  ),
  'Basic Bounce': Coaching(
    setup: [
      'Check the rope length and clear space around and above you.',
      'Stand on a flat surface with a little give, in supportive shoes.',
    ],
    steps: [
      'Turn the rope with your wrists.',
      'Hop with both feet just high enough to clear it.',
      'Land softly on the balls of your feet.',
    ],
    breathing: 'Breathe in a steady rhythm.',
    cues: ['Small hops', 'Turn from wrists'],
    mistakes: [
      CoachingMistake(
        mistake: 'The jumps are too high.',
        question: 'Did your feet stay close to the floor?',
        fix: 'Slow the rope and make smaller hops.',
      ),
      CoachingMistake(
        mistake: 'The arms swing wide.',
        question: 'Did your elbows stay close to your sides?',
        fix: 'Move only your wrists and forearms.',
      ),
    ],
  ),
  'Alternate Foot Skip': Coaching(
    setup: [
      'Check the rope length and clear space around you.',
      'Stand on a flat surface in supportive shoes.',
    ],
    steps: [
      'Turn the rope with your wrists.',
      'Hop over it on one foot, then the other, like a light jog.',
      'Keep your steps low and quiet.',
    ],
    breathing: 'Breathe in a steady rhythm.',
    cues: ['Light feet', 'Stay tall'],
    mistakes: [
      CoachingMistake(
        mistake: 'Landings are heavy.',
        question: 'Did you land quietly?',
        fix: 'Slow down and lift your feet less.',
      ),
      CoachingMistake(
        mistake: 'You look down and hunch.',
        question: 'Did your chest stay tall?',
        fix: 'Look straight ahead.',
      ),
    ],
  ),
  'Boxer Skip': Coaching(
    setup: [
      'Check the rope length and clear space around you.',
      'Get comfortable with the basic bounce first.',
    ],
    steps: [
      'Hop lightly with your weight on one foot, the other tapping.',
      'Shift to the other side after a hop or two.',
      'Keep the rope turning at a steady rhythm.',
    ],
    breathing: 'Breathe in a steady rhythm.',
    cues: ['Gentle shifts', 'Small hops'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips swing widely.',
        question: 'Did your weight shifts stay small?',
        fix: 'Go back to the basic bounce and add a gentle sway.',
      ),
      CoachingMistake(
        mistake: 'The rhythm breaks down.',
        question: 'Did the rope keep an even pace?',
        fix: 'Slow the rope down.',
      ),
    ],
  ),
  'High-Knee Rope Skip': Coaching(
    setup: [
      'Check the rope length and clear space around and above you.',
      'Get comfortable with the alternate foot skip first.',
    ],
    steps: [
      'Turn the rope steadily.',
      'Skip while lifting each knee toward hip height.',
      'Land softly on the balls of your feet.',
    ],
    breathing: 'Breathe in a steady rhythm.',
    cues: ['Stay tall', 'Land softly'],
    mistakes: [
      CoachingMistake(
        mistake: 'You lean back to lift the knees.',
        question: 'Did your chest stay over your hips?',
        fix: 'Lift your knees lower.',
      ),
      CoachingMistake(
        mistake: 'Landings are loud.',
        question: 'Did you land quietly?',
        fix: 'Slow down.',
      ),
    ],
  ),
  'Rope Jack': Coaching(
    setup: [
      'Check the rope length and clear space around you.',
      'Get comfortable with the basic bounce first.',
    ],
    steps: [
      'Hop over the rope and land with feet apart.',
      'On the next turn, land with them together.',
      'Keep alternating.',
    ],
    breathing: 'Breathe in a steady rhythm.',
    cues: ['Narrow jacks', 'Knees soft'],
    mistakes: [
      CoachingMistake(
        mistake: 'The feet go very wide.',
        question: 'Did your feet stay about hip to shoulder width?',
        fix: 'Make the jack smaller.',
      ),
      CoachingMistake(
        mistake: 'The knees cave inward.',
        question: 'Did your knees follow your toes?',
        fix: 'Slow down or return to the basic bounce.',
      ),
    ],
  ),
  'Double Under': Coaching(
    setup: [
      'Warm up first and clear extra space around and above you.',
      'Be comfortable with the basic bounce before trying this.',
    ],
    steps: [
      'Jump a little higher, keeping your body straight.',
      'Flick your wrists quickly so the rope passes twice.',
      'Land softly and reset when you need to.',
    ],
    breathing: 'Breathe out with the jump and stay relaxed.',
    cues: ['Quick wrists', 'Land softly'],
    mistakes: [
      CoachingMistake(
        mistake: 'You kick your heels back or pike.',
        question: 'Did your body stay mostly straight?',
        fix: 'Practice higher single jumps first.',
      ),
      CoachingMistake(
        mistake: 'Landings get heavy.',
        question: 'Did you land quietly with soft knees?',
        fix: 'Rest, or mix single jumps between tries.',
      ),
    ],
  ),
  'Fast Feet': Coaching(
    setup: [
      'Stand with feet hip-width apart on a non-slip floor.',
      'Bend your knees and hinge slightly forward.',
    ],
    steps: [
      'Lift onto the balls of your feet.',
      'Tap your feet quickly in place.',
      'Keep your arms relaxed and your chest up.',
    ],
    breathing: 'Keep breathing. Do not hold your breath.',
    cues: ['Stay low', 'Quick, light taps'],
    mistakes: [
      CoachingMistake(
        mistake: 'You stand upright.',
        question: 'Did you stay low with bent knees?',
        fix: 'Sit your hips back and slow down until it feels steady.',
      ),
      CoachingMistake(
        mistake: 'The feet slap the floor.',
        question: 'Did your feet stay light?',
        fix: 'Lift them less.',
      ),
    ],
  ),
  'Shadow Boxing': Coaching(
    setup: [
      'Stand with one foot slightly ahead, knees soft.',
      'Raise your fists by your chin and clear space around you.',
    ],
    steps: [
      'Punch one arm forward without locking the elbow.',
      'Bring it back to your chin as you punch with the other.',
      'Bounce lightly and turn your hips with each punch.',
    ],
    breathing: 'Breathe out with each punch.',
    cues: ['Hands back to chin', 'Soft elbows'],
    mistakes: [
      CoachingMistake(
        mistake: 'The elbows snap straight.',
        question: 'Did your elbows stay slightly soft?',
        fix: 'Punch a little shorter and with less force.',
      ),
      CoachingMistake(
        mistake: 'The shoulders tense up to your ears.',
        question: 'Did your shoulders stay relaxed?',
        fix: 'Slow down and loosen your hands.',
      ),
    ],
  ),
  'Plank Jack': Coaching(
    setup: [
      'Start in a plank with hands under your shoulders and feet together.',
      'Make your body straight.',
    ],
    steps: [
      'Hop your feet apart.',
      'Hop them back together.',
      'Keep your hips level.',
    ],
    breathing: 'Breathe in a steady rhythm.',
    cues: ['Hips level', 'Push floor away'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips bounce or sag.',
        question: 'Did your hips stay level?',
        fix: 'Step one foot out at a time.',
      ),
      CoachingMistake(
        mistake: 'The wrists or shoulders ache.',
        question: 'Did your wrists and shoulders feel comfortable?',
        fix: 'Rest, or do it on your forearms. Stop if it hurts.',
      ),
    ],
  ),
  'Skater Hop': Coaching(
    setup: [
      'Stand on a non-slip floor with plenty of space to both sides.',
      'Soften your knees.',
    ],
    steps: [
      'Leap sideways onto one foot.',
      'Let the other leg trail behind.',
      'Land softly, find your balance, then leap back.',
    ],
    breathing: 'Breathe in a steady rhythm.',
    cues: ['Stick the landing', 'Knee over toes'],
    mistakes: [
      CoachingMistake(
        mistake: 'The landing knee caves inward.',
        question: 'Did your knee stay in line with your toes?',
        fix: 'Make the leap shorter, or step instead.',
      ),
      CoachingMistake(
        mistake: 'You wobble and rush.',
        question: 'Did you balance on each landing?',
        fix: 'Pause after each one and tap your back foot down.',
      ),
    ],
  ),
  'Tuck Jump': Coaching(
    setup: [
      'Warm up first on a non-slip floor with a little give.',
      'Clear space around and above you.',
    ],
    steps: [
      'Dip into a small squat.',
      'Jump and lift your knees toward your chest.',
      'Land softly and reset before the next jump.',
    ],
    breathing: 'Breathe out as you jump.',
    cues: ['Land softly', 'Reset each jump'],
    mistakes: [
      CoachingMistake(
        mistake: 'The landings are stiff or loud.',
        question: 'Did you land quietly with bent knees?',
        fix: 'Jump lower without the tuck.',
      ),
      CoachingMistake(
        mistake: 'The knees cave on landing.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Stop and practice small squat jumps.',
      ),
      CoachingMistake(
        mistake: 'The chest drops to meet the knees.',
        question: 'Did your chest stay up?',
        fix: 'Lift your knees less high.',
      ),
    ],
  ),
  'Medicine Ball Slam': Coaching(
    setup: [
      'Use a slam ball made not to bounce high, on a floor that can take it.',
      'Clear people and objects away and stand with feet shoulder-width apart.',
    ],
    steps: [
      'Lift the ball overhead without arching your back.',
      'Throw it down just in front of your feet, bending your hips and knees.',
      'Keep your face back, then pick it up or catch a small bounce.',
    ],
    breathing: 'Breathe in as you lift. Breathe out sharply as you slam.',
    cues: ['Face back from the ball', 'Flat back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds to pick up the ball.',
        question: 'Did you bend your hips and knees with a flat back?',
        fix: 'Squat down to get the ball.',
      ),
      CoachingMistake(
        mistake: 'The ball bounces up at you.',
        question: 'Did the bounce stay low and away from your face?',
        fix: 'Stop and use a ball made for slams.',
      ),
      CoachingMistake(
        mistake: 'The lower back arches overhead.',
        question: 'Did your ribs stay down?',
        fix:
            'Use a lighter ball and lift only as high as you can without arching.',
      ),
    ],
  ),
  'Marching in Place': Coaching(
    setup: [
      'Stand tall with feet hip-width apart.',
      'Hold a chair or wall if you need balance.',
    ],
    steps: [
      'Lift one knee toward hip height as the opposite arm swings forward.',
      'Set that foot down.',
      'Switch sides at a steady pace.',
    ],
    breathing: 'Breathe in a steady rhythm.',
    cues: ['Stand tall', 'One foot always down'],
    mistakes: [
      CoachingMistake(
        mistake: 'You lean back to lift the knees.',
        question: 'Did your chest stay over your hips?',
        fix: 'Lift your knees lower.',
      ),
      CoachingMistake(
        mistake: 'The march turns into a hop.',
        question: 'Did one foot stay on the floor?',
        fix: 'Slow down.',
      ),
    ],
  ),
};
