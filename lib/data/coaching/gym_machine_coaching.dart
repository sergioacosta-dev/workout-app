import '../../domain/coaching.dart';

const gymMachineCoaching = <String, Coaching>{
  'Smith Machine Squat': Coaching(
    rep: 'squat down and stand back up.',
    setup: [
      'Set the safety stops just below your lowest position.',
      'Set the bar just below shoulder height.',
      'Rest it on your upper back muscles, with your feet slightly in front of the bar. Start light.',
    ],
    steps: [
      'Stand up and rotate the bar off its hooks.',
      'Lower with control until your thighs are near level, or as far as is comfortable.',
      'Press through your whole foot to stand.',
      'After the last rep, rotate the bar back onto the hooks.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you stand.',
    cues: ['Whole foot down', 'Hook it after'],
    mistakes: [
      CoachingMistake(
        mistake: 'The heels lift.',
        question: 'Did your heels stay down?',
        fix: 'Move your feet a little forward.',
      ),
      CoachingMistake(
        mistake: 'The knees cave inward.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Push your knees out and use less weight.',
      ),
    ],
  ),
  'Smith Machine Bench Press': Coaching(
    rep: 'lower the bar to your chest and press it up.',
    setup: [
      'Place the bench so the bar comes down to your mid-chest.',
      'Set the safety stops just below chest height.',
      'Grip a little wider than your shoulders, thumbs around the bar.',
    ],
    steps: [
      'Press up slightly and rotate the bar off the hooks.',
      'Lower it with control to your mid-chest.',
      'Press until your arms are straight.',
      'After the last rep, rotate the bar back onto the hooks.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you press.',
    cues: ['Thumbs around the bar', 'Hook it after'],
    mistakes: [
      CoachingMistake(
        mistake: 'The bar lands near the neck.',
        question: 'Did the bar come down to your mid-chest?',
        fix: 'Slide the bench until it does.',
      ),
      CoachingMistake(
        mistake: 'The bar bounces off the chest.',
        question: 'Did you touch your chest softly each rep?',
        fix: 'Lower more slowly.',
      ),
    ],
  ),
  'Smith Machine Shoulder Press': Coaching(
    rep: 'press the bar overhead and lower it to chin height.',
    setup: [
      'Sit tall on the bench with the bar path just in front of your face.',
      'Set the safety stops just below chin height.',
      'Grip a little wider than your shoulders.',
    ],
    steps: [
      'Rotate the bar off the hooks at about chin height.',
      'Press until your arms are straight.',
      'Lower slowly to chin height.',
      'After the last rep, rotate the bar back onto the hooks.',
    ],
    breathing: 'Breathe out as you press. Breathe in as you lower.',
    cues: ['Ribs down', 'Bar in front'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The bar goes behind the neck.',
        question: 'Did the bar stay in front of your face?',
        fix: 'Always lower in front. Behind the neck strains shoulders.',
      ),
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your ribs stay down?',
        fix: 'Use less weight, or add a back pad.',
      ),
    ],
  ),
  'Hack Squat': Coaching(
    rep: 'lower yourself and press back up.',
    setup: [
      'Set your back and shoulders against the pads.',
      'Place your feet hip-width apart, a little forward on the platform.',
      'Find the release handles before adding weight.',
    ],
    steps: [
      'Straighten your legs a little and release the handles.',
      'Lower until your knees bend about 90 degrees.',
      'Press up, stopping just short of locked knees.',
      'After the last rep, set the handles before you relax.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you press.',
    cues: ['Back on the pad', 'Soft knees at the top'],
    mistakes: [
      CoachingMistake(
        mistake: 'The heels lift off the platform.',
        question: 'Did your heels stay down?',
        fix: 'Move your feet higher on the platform.',
      ),
      CoachingMistake(
        mistake: 'The knees cave inward.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Push your knees out and use less weight.',
      ),
    ],
  ),
  'Leg Press Calf Raise': Coaching(
    rep: 'push through your toes and let your heels come back.',
    setup: [
      'Place the balls of your feet on the bottom edge of the platform.',
      'Keep the safety catches engaged if the machine allows it. If not, start very light.',
      'Keep your knees straight but not locked.',
    ],
    steps: [
      'Push the platform away with your toes.',
      'Pause briefly.',
      'Let your heels come back slowly for a stretch.',
    ],
    breathing: 'Breathe out as you push. Breathe in as you return.',
    cues: ['Feet secure', 'Full slow range'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The feet slide toward the edge.',
        question: 'Did your feet stay secure?',
        fix: 'Reset them with more of the ball on the platform.',
      ),
      CoachingMistake(
        mistake: 'The knees bend to help.',
        question: 'Did only your ankles move?',
        fix: 'Use less weight.',
      ),
    ],
  ),
  'Machine Leg Extension': Coaching(
    rep: 'straighten your legs and lower them.',
    setup: [
      'Set the back pad so your knees line up with the machine pivot.',
      'Set the roller on your lower shins, just above your feet.',
      'Hold the side handles. Start light.',
    ],
    steps: [
      'Straighten your knees smoothly.',
      'Pause without slamming them straight.',
      'Lower slowly.',
    ],
    breathing: 'Breathe out as you lift. Breathe in as you lower.',
    cues: ['No kicking', 'Hips stay down'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The legs swing up fast.',
        question: 'Did you lift smoothly?',
        fix: 'Use a lighter setting.',
      ),
      CoachingMistake(
        mistake: 'The knees hurt.',
        question: 'Did your knees feel comfortable?',
        fix: 'Stop. Check the pivot position, shorten the range or skip it.',
      ),
    ],
  ),
  'Machine Leg Curl': Coaching(
    rep: 'curl your heels in and let them return.',
    setup: [
      'Line your knees up with the machine pivot.',
      'Set the roller just above your heels, behind your ankles.',
      'Adjust any thigh pad so you stay in place.',
    ],
    steps: [
      'Bend your knees and pull the pad toward you.',
      'Pause briefly.',
      'Return slowly until your legs are almost straight.',
    ],
    breathing: 'Breathe out as you curl. Breathe in as you return.',
    cues: ['Hips stay down', 'Slow return'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The hips lift off the pad.',
        question: 'Did your hips stay put?',
        fix: 'Use a lighter setting.',
      ),
      CoachingMistake(
        mistake: 'The weight drops on the way back.',
        question: 'Did you control the return?',
        fix: 'Count to three on the way back.',
      ),
    ],
  ),
  'Machine Hip Abduction': Coaching(
    rep: 'push your knees apart and bring them together.',
    setup: [
      'Sit all the way back with your feet on the rests.',
      'Place the pads against the outsides of your knees.',
    ],
    steps: [
      'Push your knees apart.',
      'Pause briefly.',
      'Bring them back slowly without letting the weights clank.',
    ],
    breathing: 'Breathe out as you push. Breathe in as you return.',
    cues: ['Sit back', 'Slow return'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'You rock to push the pads.',
        question: 'Did your upper body stay still?',
        fix: 'Use a lighter setting.',
      ),
      CoachingMistake(
        mistake: 'The legs snap back together.',
        question: 'Did you control the return?',
        fix: 'Count to three on the way back.',
      ),
    ],
  ),
  'Machine Hip Adduction': Coaching(
    rep: 'squeeze your knees together and open them.',
    setup: [
      'Sit all the way back with your feet on the rests.',
      'Set the starting width to a gentle, comfortable stretch.',
    ],
    steps: [
      'Squeeze your legs together.',
      'Pause briefly.',
      'Open slowly to the start.',
    ],
    breathing: 'Breathe out as you squeeze. Breathe in as you open.',
    cues: ['Gentle start width', 'Slow open'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The start width strains the groin.',
        question: 'Did the open position feel comfortable?',
        fix: 'Narrow the starting position.',
      ),
      CoachingMistake(
        mistake: 'The legs fly open.',
        question: 'Did you control the way back?',
        fix: 'Use a lighter setting.',
      ),
    ],
  ),
  'Machine Calf Raise': Coaching(
    rep: 'rise onto your toes and lower your heels.',
    setup: [
      'Set the pads so you can stand or sit comfortably under them.',
      'Place the balls of your feet on the step, heels free.',
      'Release the safety handle if there is one.',
    ],
    steps: [
      'Rise onto your toes.',
      'Pause at the top.',
      'Lower your heels slowly until you feel a stretch.',
      'Reset the safety handle when you finish.',
    ],
    breathing: 'Breathe out as you rise. Breathe in as you lower.',
    cues: ['Pause at the top', 'Slow heels'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'You bounce at the bottom.',
        question: 'Did you move without bouncing?',
        fix: 'Pause briefly at the bottom.',
      ),
      CoachingMistake(
        mistake: 'Only a tiny movement.',
        question: 'Did you use your full comfortable range?',
        fix: 'Use a lighter setting.',
      ),
    ],
  ),
  'Machine Seated Row': Coaching(
    rep: 'pull the handles back and let them return.',
    setup: [
      'Set the seat so the handles are about lower-chest height.',
      'Adjust the chest pad so you can just reach the handles.',
    ],
    steps: [
      'Draw your shoulders down.',
      'Pull your elbows back past your ribs.',
      'Pause, then return slowly.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as you return.',
    cues: ['Chest on the pad', 'Shoulders down'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The chest leaves the pad.',
        question: 'Did your chest stay on the pad?',
        fix: 'Use a lighter setting.',
      ),
      CoachingMistake(
        mistake: 'The shoulders shrug.',
        question: 'Did your shoulders stay down?',
        fix: 'Reset them before each pull.',
      ),
    ],
  ),
  'Machine Chest Press': Coaching(
    rep: 'press the handles out and bring them back.',
    setup: [
      'Set the seat so the handles line up with your mid-chest.',
      'Keep your back and head on the pad and your feet flat.',
    ],
    steps: [
      'Press the handles forward.',
      'Stop just short of locked elbows.',
      'Return slowly to a comfortable stretch.',
    ],
    breathing: 'Breathe out as you press. Breathe in as you return.',
    cues: ['Back on the pad', 'Soft elbows'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The shoulders roll forward off the pad.',
        question: 'Did your shoulders stay back?',
        fix: 'Use a lighter setting.',
      ),
      CoachingMistake(
        mistake: 'The handles sit too high.',
        question: 'Were your hands level with your mid-chest?',
        fix: 'Raise the seat one notch.',
      ),
    ],
  ),
  'Machine Shoulder Press': Coaching(
    rep: 'press the handles up and lower them.',
    setup: [
      'Set the seat so the handles start about shoulder height.',
      'Keep your back on the pad and feet flat.',
    ],
    steps: [
      'Press up until your arms are nearly straight.',
      'Pause briefly.',
      'Lower slowly to the start.',
    ],
    breathing: 'Breathe out as you press. Breathe in as you lower.',
    cues: ['Back on the pad', 'Ribs down'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches off the pad.',
        question: 'Did your back stay on the pad?',
        fix: 'Use a lighter setting.',
      ),
      CoachingMistake(
        mistake: 'The shoulders pinch.',
        question: 'Did your shoulders feel comfortable?',
        fix: 'Try the other grip or shorten the range.',
      ),
    ],
  ),
  'Pec Deck Fly': Coaching(
    rep: 'bring your arms together and open them.',
    setup: [
      'Set the seat so your hands or forearms are at chest height.',
      'Set the arms so you start with only a gentle stretch.',
      'Keep your back on the pad.',
    ],
    steps: [
      'Bring your arms together.',
      'Pause and squeeze.',
      'Open slowly to the start.',
    ],
    breathing: 'Breathe out as you close. Breathe in as you open.',
    cues: ['Soft elbows', 'Shoulders back'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The arms start too far back.',
        question: 'Did the open position feel comfortable?',
        fix: 'Move the start position forward.',
      ),
      CoachingMistake(
        mistake: 'The shoulders roll forward.',
        question: 'Did your shoulders stay on the pad?',
        fix: 'Use a lighter setting.',
      ),
    ],
  ),
  'Machine Assisted Pull-Up': Coaching(
    rep: 'pull yourself up and lower until your arms are straight.',
    setup: [
      'Choose plenty of weight first. Here more weight makes it easier.',
      'Hold the handles, then put one knee or foot on the pad, then the other.',
      'Let your arms straighten.',
    ],
    steps: [
      'Draw your shoulders down.',
      'Pull your elbows toward your ribs until your chin nears the bar.',
      'Lower slowly until your arms are straight.',
      'To get off, step off one leg at a time while holding on. The pad rises.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as you lower.',
    cues: ['Shoulders down first', 'Hold on to exit'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The pad springs up when you step off.',
        question: 'Did you keep hold while getting off?',
        fix: 'Hold the handles and guide the pad up with your knee.',
      ),
      CoachingMistake(
        mistake: 'You drop quickly on the way down.',
        question: 'Did you lower with control?',
        fix: 'Add more assistance weight.',
      ),
    ],
  ),
};
