import '../../domain/coaching.dart';

const strengthBodyweightCoaching = <String, Coaching>{
  'Push-Up': Coaching(
    rep: 'lower and push back up.',
    setup: [
      'Place your hands on the floor a little wider than your shoulders.',
      'Step your feet back so your body is straight from head to heels.',
      'Tighten your stomach and glutes.',
    ],
    steps: [
      'Bend your elbows and lower your chest toward the floor.',
      'Stop just above the floor, or as low as you can stay straight.',
      'Push the floor away until your arms are straight.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you push.',
    cues: ['One straight line', 'Elbows angled back'],
    mistakes: [
      CoachingMistake(
        mistake: 'Hips sag or stick up.',
        question: 'Did your body stay in a straight line?',
        fix:
            'Squeeze your glutes and stomach. If you cannot hold the line, do them on your knees.',
      ),
      CoachingMistake(
        mistake: 'Elbows flare straight out.',
        question: 'Did your elbows point back at an angle?',
        fix:
            'Turn the creases of your elbows forward and keep your elbows nearer your ribs.',
      ),
      CoachingMistake(
        mistake: 'The head drops toward the floor.',
        question: 'Did your head stay in line with your back?',
        fix: 'Look at the floor slightly ahead of your hands.',
      ),
    ],
  ),
  'Wall Sit': Coaching(
    setup: [
      'Stand with your back flat against a sturdy wall.',
      'Walk your feet forward about two steps, hip-width apart.',
    ],
    steps: [
      'Slide down toward a position with your thighs parallel to the floor.',
      'Stop higher if you cannot get there comfortably.',
      'Hold still, then push through your feet to slide back up.',
    ],
    breathing: 'Breathe slowly and steadily. Do not hold your breath.',
    cues: ['Knees over ankles', 'Weight in your heels'],
    mistakes: [
      CoachingMistake(
        mistake: 'Knees drift past the toes.',
        question: 'Did your knees stay above your ankles?',
        fix: 'Move your feet farther from the wall.',
      ),
      CoachingMistake(
        mistake: 'Knees fall inward.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Press your knees gently outward.',
      ),
      CoachingMistake(
        mistake: 'Hands push on the thighs.',
        question: 'Did you hold it without pushing on your legs?',
        fix:
            'Let your arms hang or rest them against the wall, and sit a little higher.',
      ),
    ],
  ),
  'Diamond Push-Up': Coaching(
    rep: 'lower and push back up.',
    setup: [
      'Place your hands under your chest with thumbs and index fingers close.',
      'Step back so your body is straight from head to heels.',
    ],
    steps: [
      'Lower your chest toward your hands with your elbows close to your sides.',
      'Stop where you can stay straight and comfortable.',
      'Push back up until your arms are straight.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you push.',
    cues: ['Elbows close', 'One straight line'],
    mistakes: [
      CoachingMistake(
        mistake: 'The elbows flare wide.',
        question: 'Did your elbows stay close to your body?',
        fix: 'Place your hands a little wider, or do the move from your knees.',
      ),
      CoachingMistake(
        mistake: 'The hips sag.',
        question: 'Did your body stay in a straight line?',
        fix: 'Squeeze your glutes and stomach, or drop to your knees.',
      ),
      CoachingMistake(
        mistake: 'Wrists hurt.',
        question: 'Did your wrists feel comfortable?',
        fix:
            'Stop. Widen your hands, and switch to a regular push-up if it still bothers you.',
      ),
    ],
  ),
  'Archer Push-Up': Coaching(
    rep: 'lower toward one hand and push back to the center. Each side counts as 1 rep.',
    setup: [
      'Set your hands much wider than your shoulders, fingers turned slightly out.',
      'Step back so your body is straight.',
    ],
    steps: [
      'Bend one elbow and shift your chest toward that hand, keeping the other arm straight.',
      'Push back to the center.',
      'Switch sides on the next rep.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you push.',
    cues: ['Hips level', 'Control the shift'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips twist.',
        question: 'Did your hips stay level?',
        fix: 'Widen your feet or do the move from your knees.',
      ),
      CoachingMistake(
        mistake: 'The straight arm\'s elbow or shoulder takes too much strain.',
        question: 'Did your straight arm feel comfortable?',
        fix: 'Allow a slight bend, go less deep, and stop if it hurts.',
      ),
    ],
  ),
  'Superman': Coaching(
    rep: 'lift your arms and legs and lower them.',
    setup: [
      'Lie face down with your arms stretched ahead and legs straight.',
      'Rest your forehead just above the floor.',
    ],
    steps: [
      'Lift your arms and legs a few inches together.',
      'Pause while looking at the floor.',
      'Lower them slowly.',
    ],
    breathing: 'Breathe out as you lift. Breathe in as you lower.',
    cues: ['Long, not high', 'Look down'],
    mistakes: [
      CoachingMistake(
        mistake: 'The neck cranes up.',
        question: 'Did your eyes stay on the floor?',
        fix: 'Keep your head in line with your back.',
      ),
      CoachingMistake(
        mistake: 'You lift as high as you can and pinch your back.',
        question: 'Did your lower back feel comfortable?',
        fix: 'Lift lower and reach your arms and legs long. Stop if it hurts.',
      ),
    ],
    startsWithLift: true,
  ),
  'Wall Push-Up': Coaching(
    rep: 'lower toward the wall and push back.',
    setup: [
      'Stand about an arm\'s length from a solid wall.',
      'Place your hands on it at chest height, a little wider than your shoulders.',
    ],
    steps: [
      'Bend your elbows and bring your chest toward the wall.',
      'Stop just before your face reaches it.',
      'Push back until your arms are straight.',
    ],
    breathing: 'Breathe in toward the wall. Breathe out as you push.',
    cues: ['One straight line', 'Elbows angled down'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips stay back while the chest moves.',
        question: 'Did your body move as one straight line?',
        fix: 'Tighten your stomach and glutes.',
      ),
      CoachingMistake(
        mistake: 'The elbows flare straight out.',
        question: 'Did your elbows angle down toward your ribs?',
        fix: 'Lower your hands slightly and bring your elbows in.',
      ),
      CoachingMistake(
        mistake: 'The feet slide.',
        question: 'Did your feet stay planted?',
        fix: 'Wear shoes with grip or move your feet closer to the wall.',
      ),
    ],
  ),
  'Knee Push-Up': Coaching(
    rep: 'lower and push back up.',
    setup: [
      'Kneel and place your hands a little wider than your shoulders.',
      'Walk your hands forward until you are straight from knees to head.',
    ],
    steps: [
      'Bend your elbows and lower your chest toward the floor.',
      'Stop where you can stay straight.',
      'Push back up.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you push.',
    cues: ['Straight from knees', 'Elbows angled back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips stay bent.',
        question: 'Were you straight from your knees to your head?',
        fix: 'Move your hips forward and squeeze your glutes.',
      ),
      CoachingMistake(
        mistake: 'The elbows flare straight out.',
        question: 'Did your elbows point back at an angle?',
        fix: 'Keep your elbows nearer your ribs.',
      ),
    ],
  ),
  'Pike Push-Up': Coaching(
    rep: 'lower your head toward the floor and press back up.',
    setup: [
      'Place your hands and feet on the floor with your hips high in an upside-down V.',
      'Set your hands about shoulder-width apart.',
    ],
    steps: [
      'Bend your elbows to lower your head toward the floor just ahead of your hands.',
      'Stop before your head touches.',
      'Press back up.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you press.',
    cues: ['Hips high', 'Head goes forward'],
    mistakes: [
      CoachingMistake(
        mistake: 'The elbows flare wide.',
        question: 'Did your elbows point back at an angle?',
        fix: 'Bring your elbows in and go less deep.',
      ),
      CoachingMistake(
        mistake: 'You drop onto your head.',
        question: 'Did you stop your head above the floor with control?',
        fix: 'Lower less far and put a cushion under your head area.',
      ),
      CoachingMistake(
        mistake: 'It turns into a regular push-up.',
        question: 'Did your hips stay high?',
        fix: 'Walk your feet a little closer to your hands.',
      ),
    ],
  ),
  'Prone Y Raise': Coaching(
    rep: 'raise your arms and lower them.',
    setup: [
      'Lie face down with your arms overhead in a Y shape.',
      'Rest your forehead just above the floor.',
    ],
    steps: [
      'Lift your arms a few inches while drawing your shoulder blades down and together.',
      'Pause.',
      'Lower slowly.',
    ],
    breathing: 'Breathe out as you lift. Breathe in as you lower.',
    cues: ['Shoulders down', 'Look at the floor'],
    mistakes: [
      CoachingMistake(
        mistake: 'The shoulders shrug.',
        question: 'Did your shoulders stay away from your ears?',
        fix:
            'Lift lower and think of pulling your shoulder blades toward your hips.',
      ),
      CoachingMistake(
        mistake: 'The chest heaves up using the lower back.',
        question: 'Did your chest stay close to the floor?',
        fix: 'Move only your arms and shoulder blades.',
      ),
    ],
    startsWithLift: true,
  ),
  'Prone T Raise': Coaching(
    rep: 'raise your arms and lower them.',
    setup: [
      'Lie face down with your arms straight out to the sides in a T.',
      'Rest your forehead just above the floor.',
    ],
    steps: [
      'Lift your arms off the floor and squeeze your shoulder blades together.',
      'Pause.',
      'Lower slowly.',
    ],
    breathing: 'Breathe out as you lift. Breathe in as you lower.',
    cues: ['Squeeze shoulder blades', 'Neck long'],
    mistakes: [
      CoachingMistake(
        mistake: 'The head lifts high.',
        question: 'Did your eyes stay on the floor?',
        fix: 'Keep your neck in line with your back.',
      ),
      CoachingMistake(
        mistake: 'The elbows bend a lot to cheat the lift.',
        question: 'Did your arms stay mostly straight?',
        fix: 'Lift lower with a soft elbow.',
      ),
    ],
    startsWithLift: true,
  ),
  'Reverse Snow Angel': Coaching(
    rep: 'sweep your arms overhead and back to your sides.',
    setup: [
      'Lie face down with your forehead just above the floor.',
      'Hover your arms by your sides, palms down.',
    ],
    steps: [
      'Sweep your arms slowly out and up until they are overhead.',
      'Sweep them back to your sides.',
      'Keep going at a slow, even pace.',
    ],
    breathing: 'Breathe slowly and steadily.',
    cues: ['Slow arcs', 'Look down'],
    mistakes: [
      CoachingMistake(
        mistake: 'The arms rush.',
        question: 'Did your arms move slowly and smoothly?',
        fix: 'Halve your speed.',
      ),
      CoachingMistake(
        mistake: 'The shoulders pinch.',
        question: 'Did your shoulders feel comfortable?',
        fix:
            'Make the arc smaller or rest your arms between sweeps. Stop if it hurts.',
      ),
    ],
    timerOnly: true,
  ),
  'Swimmer': Coaching(
    rep: 'one lift of an arm and the opposite leg. Each side counts as 1 rep.',
    setup: [
      'Lie face down with your arms stretched ahead and legs straight.',
      'Lift your arms, chest and legs just off the floor.',
    ],
    steps: [
      'Raise your right arm and left leg a little higher.',
      'Switch to your left arm and right leg.',
      'Keep alternating in a steady rhythm.',
    ],
    breathing: 'Breathe steadily. Do not hold your breath.',
    cues: ['Small movements', 'Look down'],
    mistakes: [
      CoachingMistake(
        mistake: 'The movements get big and jerky.',
        question: 'Did your movements stay small and smooth?',
        fix: 'Slow down and lift less high.',
      ),
      CoachingMistake(
        mistake: 'The lower back feels pinched.',
        question: 'Did your lower back feel comfortable?',
        fix: 'Lift lower or rest. Stop if it hurts.',
      ),
    ],
    timerOnly: true,
  ),
  'Superman Hold': Coaching(
    setup: [
      'Lie face down with your arms stretched ahead and legs straight.',
      'Keep your eyes on the floor.',
    ],
    steps: [
      'Lift your arms, chest and legs a few inches.',
      'Hold while reaching long.',
      'Lower gently when you can no longer hold comfortably.',
    ],
    breathing: 'Take slow, steady breaths.',
    cues: ['Reach long', 'Look down'],
    mistakes: [
      CoachingMistake(
        mistake: 'Breath is held.',
        question: 'Did you keep breathing?',
        fix: 'Lift lower so you can breathe normally.',
      ),
      CoachingMistake(
        mistake: 'The neck cranes up.',
        question: 'Did your head stay in line with your back?',
        fix: 'Look at the floor just below you.',
      ),
      CoachingMistake(
        mistake: 'The lower back pinches.',
        question: 'Did your lower back feel comfortable?',
        fix: 'Lift less, or lift only your arms. Stop if it hurts.',
      ),
    ],
  ),
  'Prone Y-T-W Raise': Coaching(
    rep: 'one Y, one T and one W lift together.',
    setup: [
      'Lie face down with your forehead just above the floor.',
      'Reach your arms overhead in a Y.',
    ],
    steps: [
      'Lift your arms in the Y, then lower.',
      'Move to a T, lift and lower.',
      'Bend your elbows into a W, lift and lower, then start again.',
    ],
    breathing: 'Breathe out on each lift. Breathe in on each lower.',
    cues: ['Squeeze shoulder blades', 'Neck long'],
    mistakes: [
      CoachingMistake(
        mistake: 'The letters blur together.',
        question: 'Did you lift and lower fully in each shape?',
        fix: 'Slow down and pause at the top of each one.',
      ),
      CoachingMistake(
        mistake: 'The shoulders shrug.',
        question: 'Did your shoulders stay away from your ears?',
        fix: 'Lift lower and draw your shoulder blades down.',
      ),
    ],
    timerOnly: true,
  ),
  'Wall Angel': Coaching(
    rep: 'slide your arms up the wall and back down.',
    setup: [
      'Stand with your upper back against a wall, feet a little forward and knees soft.',
      'Bend your elbows beside your ribs with your arms toward the wall.',
    ],
    steps: [
      'Slide your arms up the wall only as far as is comfortable.',
      'Pause with your ribs down.',
      'Slide them slowly back down.',
    ],
    breathing: 'Breathe out as you slide up. Breathe in as you slide down.',
    cues: ['Ribs down', 'Shoulders relaxed'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches away from the wall.',
        question: 'Did your ribs stay down?',
        fix: 'Slide less high.',
      ),
      CoachingMistake(
        mistake: 'The arms are forced against the wall.',
        question: 'Did your shoulders feel comfortable?',
        fix: 'Let your arms come off the wall a little. Stop if it hurts.',
      ),
    ],
    startsWithLift: true,
  ),
};
