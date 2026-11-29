import '../../domain/coaching.dart';

const gymStrengthCoaching = <String, Coaching>{
  'Barbell Bench Press': Coaching(
    rep: 'lower the bar to your chest and press it up.',
    setup: [
      'Set the bench inside the rack with the safety bars just below chest height when you lie down.',
      'Lie with your eyes under the bar, feet flat on the floor.',
      'Grip a little wider than your shoulders, thumbs wrapped around the bar.',
      'No safety bars? Use a spotter. Start with the empty bar.',
    ],
    steps: [
      'Pull your shoulder blades back and down into the bench.',
      'Lift the bar off the hooks and hold it over your shoulders.',
      'Lower it with control to your mid-chest.',
      'Press up until your arms are straight.',
      'After the last rep, move the bar back until it rests in the hooks.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you press.',
    cues: ['Thumbs around the bar', 'Feet stay planted'],
    mistakes: [
      CoachingMistake(
        mistake: 'The bar bounces off the chest.',
        question: 'Did you touch your chest softly each rep?',
        fix: 'Lower more slowly and pause lightly before pressing.',
      ),
      CoachingMistake(
        mistake: 'Elbows flare straight out to the sides.',
        question: 'Did your elbows stay angled toward your ribs a little?',
        fix: 'Tuck your elbows slightly so they sit below shoulder height.',
      ),
      CoachingMistake(
        mistake: 'Hips lift off the bench.',
        question: 'Did your hips stay on the bench?',
        fix: 'Use a lighter weight and keep your feet pressing the floor.',
      ),
    ],
  ),
  'Incline Dumbbell Press': Coaching(
    rep: 'press both weights up and lower them.',
    setup: [
      'Set the bench to a low incline, about 30 degrees.',
      'Sit with the dumbbells on your thighs, then lie back and bring them to your chest.',
      'Plant your feet and rest your head and back on the bench.',
    ],
    steps: [
      'Start with the weights beside your upper chest, wrists straight.',
      'Press them up until your arms are straight.',
      'Lower them slowly until your elbows are just below the bench line.',
      'To finish, bring them to your chest, then to your thighs as you sit up.',
    ],
    breathing: 'Breathe out as you press. Breathe in as you lower.',
    cues: ['Wrists over elbows', 'Lower slowly'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The bench is set so steep that the shoulders do the work.',
        question: 'Did you feel it mostly in your upper chest?',
        fix: 'Lower the incline one notch.',
      ),
      CoachingMistake(
        mistake: 'The weights drop too low and strain the shoulders.',
        question: 'Did your shoulders feel comfortable at the bottom?',
        fix: 'Stop a little higher.',
      ),
    ],
  ),
  'Cable Triceps Pushdown': Coaching(
    rep: 'push the handle down and let it rise.',
    setup: [
      'Set the pulley high and attach a bar or rope.',
      'Stand close with your feet hip-width apart, leaning forward slightly.',
      'Start with your elbows bent and tucked at your sides.',
    ],
    steps: [
      'Tighten your stomach and keep your shoulders down.',
      'Push the handle down until your arms are straight.',
      'Pause briefly.',
      'Let it rise until your forearms are about level with the floor.',
    ],
    breathing: 'Breathe out as you push. Breathe in as it rises.',
    cues: ['Elbows stay at your sides', 'Only forearms move'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'Elbows drift forward and back.',
        question: 'Did your elbows stay still?',
        fix: 'Lower the weight and pin your elbows to your sides.',
      ),
      CoachingMistake(
        mistake: 'The body leans over the handle to push it down.',
        question: 'Did your upper body stay still?',
        fix: 'Use a lighter setting.',
      ),
    ],
  ),
  'Lat Pulldown': Coaching(
    rep: 'pull the bar to your chest and let it rise.',
    setup: [
      'Adjust the thigh pads so they hold you down snugly.',
      'Grip the bar wider than your shoulders and sit down.',
      'Lean back only slightly, chest up.',
    ],
    steps: [
      'Draw your shoulders down first.',
      'Pull your elbows toward your ribs until the bar reaches your upper chest.',
      'Pause briefly.',
      'Let the bar rise slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as the bar rises.',
    cues: ['Elbows down to ribs', 'Bar stays in front'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The bar is pulled behind the neck.',
        question: 'Did the bar stay in front of your face and chest?',
        fix:
            'Always pull to your upper chest. Behind the neck strains shoulders.',
      ),
      CoachingMistake(
        mistake: 'The body swings back to move the weight.',
        question: 'Did your upper body stay mostly still?',
        fix: 'Use a lighter setting and pull with your elbows.',
      ),
    ],
  ),
  'Leg Press': Coaching(
    rep: 'lower the platform and press it back up.',
    setup: [
      'Adjust the seat so your whole back and hips rest on the pads.',
      'Place your feet hip-width apart in the middle of the platform.',
      'Find the safety catches before you load any weight.',
    ],
    steps: [
      'Press the platform up a little and release the catches.',
      'Lower it slowly until your knees bend about 90 degrees.',
      'Press through your whole foot, stopping just short of locked knees.',
      'After the last rep, set the catches before you relax.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you press.',
    cues: ['Hips stay on the pad', 'Soft knees at the top'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips curl up off the pad at the bottom.',
        question: 'Did your lower back and hips stay on the pad?',
        fix: 'Do not lower as far.',
      ),
      CoachingMistake(
        mistake: 'The knees snap straight at the top.',
        question: 'Did you keep a slight bend at the top?',
        fix: 'Stop just before your knees lock.',
      ),
      CoachingMistake(
        mistake: 'The knees cave inward.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Push your knees out and use less weight.',
      ),
    ],
  ),
  'Suspension Row': Coaching(
    rep: 'pull your chest to your hands and lower back.',
    setup: [
      'Check that the anchor is solid and rated to hold your weight.',
      'Hold the handles and walk your feet forward until you lean back.',
      'The more upright you stand, the easier it is. Start fairly upright.',
    ],
    steps: [
      'Straighten your body from head to heels.',
      'Pull your elbows back and bring your chest toward your hands.',
      'Pause with your shoulder blades together.',
      'Lower slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as you lower.',
    cues: ['Body like a plank', 'Elbows past ribs'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The hips sag.',
        question: 'Did your body stay in one straight line?',
        fix: 'Squeeze your glutes, or stand more upright.',
      ),
      CoachingMistake(
        mistake: 'The shoulders shrug toward the ears.',
        question: 'Did your shoulders stay down?',
        fix: 'Draw your shoulders down before each pull.',
      ),
    ],
  ),
  'Trap Bar Deadlift': Coaching(
    rep: 'stand up with the bar and lower it back down.',
    setup: [
      'Stand in the middle of the bar with your feet hip-width apart.',
      'Push your hips back, bend your knees and grip the middle of the handles.',
      'Lift your chest until your back is flat. Start light.',
    ],
    steps: [
      'Take a breath and tighten your stomach.',
      'Drive through your whole foot to stand.',
      'Finish tall, without leaning back.',
      'Push your hips back and bend your knees to lower the bar.',
    ],
    breathing: 'Breathe in and brace before lifting. Breathe out at the top.',
    cues: ['Flat back', 'Push the floor away'],
    startsWithLift: true,
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay flat the whole way?',
        fix: 'Use less weight, or raise the bar on blocks.',
      ),
      CoachingMistake(
        mistake: 'The hips shoot up before the bar moves.',
        question: 'Did your hips and shoulders rise together?',
        fix: 'Pull the slack out of the bar, then push with your legs.',
      ),
    ],
  ),
};
