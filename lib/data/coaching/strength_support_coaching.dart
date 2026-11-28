import '../../domain/coaching.dart';

const strengthSupportCoaching = <String, Coaching>{
  'Tricep Dip': Coaching(
    rep: 'lower and press back up.',
    setup: [
      'Use a sturdy chair without wheels, braced against a wall.',
      'Grip the front edge, move your hips just off the seat and keep your knees bent.',
    ],
    steps: [
      'Bend your elbows to lower your hips close to the chair.',
      'Stop at about 90 degrees, or higher if your shoulders prefer.',
      'Push up until your arms are straight.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you push.',
    cues: ['Shoulders down', 'Elbows point back'],
    mistakes: [
      CoachingMistake(
        mistake: 'You sink too deep.',
        question: 'Did your shoulders feel comfortable at the bottom?',
        fix: 'Go less deep. Stop if the front of your shoulder hurts.',
      ),
      CoachingMistake(
        mistake: 'The shoulders hunch to the ears.',
        question: 'Did your shoulders stay down?',
        fix: 'Press your shoulders away from your ears before each rep.',
      ),
      CoachingMistake(
        mistake: 'The hips drift far from the chair.',
        question: 'Did your back stay close to the seat?',
        fix: 'Keep your hips just in front of the edge.',
      ),
    ],
  ),
  'Incline Push-Up': Coaching(
    rep: 'lower and push back up.',
    setup: [
      'Use a bench that will not slide or tip.',
      'Place your hands on its edge and step back into a straight line.',
    ],
    steps: [
      'Bend your elbows to bring your chest toward the bench.',
      'Stop just before touching.',
      'Push back up.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you push.',
    cues: ['One straight line', 'Elbows angled back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips sag.',
        question: 'Did your body stay in a straight line?',
        fix: 'Squeeze your glutes and stomach.',
      ),
      CoachingMistake(
        mistake: 'The elbows flare straight out.',
        question: 'Did your elbows point back at an angle?',
        fix: 'Move your elbows nearer your ribs.',
      ),
    ],
  ),
  'Bench Step-Up': Coaching(
    rep: 'step up and back down, leading with one leg. Each side counts as 1 rep.',
    setup: [
      'Use a stable bench that is strong enough to stand on and will not tip.',
      'Place your whole front foot on it.',
    ],
    steps: [
      'Push through the top foot to step up.',
      'Stand tall with your hip fully straight.',
      'Step down slowly and switch the leading leg.',
    ],
    breathing: 'Breathe out as you step up. Breathe in as you step down.',
    cues: ['Whole foot on bench', 'Step down slowly'],
    mistakes: [
      CoachingMistake(
        mistake: 'You push off the floor foot.',
        question: 'Did your top leg do the work?',
        fix: 'Use a lower step.',
      ),
      CoachingMistake(
        mistake: 'The knee caves inward.',
        question: 'Did your knee stay in line with your toes?',
        fix: 'Slow down and use a lower step.',
      ),
      CoachingMistake(
        mistake: 'The bench moves.',
        question: 'Did the bench stay completely still?',
        fix: 'Stop and use a sturdier, lower surface.',
      ),
    ],
    startsWithLift: true,
  ),
  'Bench Dip': Coaching(
    rep: 'lower and press back up.',
    setup: [
      'Use a bench that will not slide or tip.',
      'Grip its edge behind you, move your hips just off it and keep your knees bent.',
    ],
    steps: [
      'Bend your elbows to lower your hips.',
      'Stop at about 90 degrees, or higher if your shoulders prefer.',
      'Press back up.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you press.',
    cues: ['Shoulders down', 'Stay near the bench'],
    mistakes: [
      CoachingMistake(
        mistake: 'You sink too deep.',
        question: 'Did your shoulders feel comfortable at the bottom?',
        fix: 'Go less deep. Stop if it hurts.',
      ),
      CoachingMistake(
        mistake: 'The elbows splay out.',
        question: 'Did your elbows point back?',
        fix: 'Keep them in line with your hands.',
      ),
    ],
  ),
  'Pull-Up': Coaching(
    rep: 'pull yourself up and lower back down.',
    setup: [
      'Check that the bar is secure.',
      'Grip it a bit wider than your shoulders with palms facing away.',
      'Hang with straight arms, using a step to reach if needed.',
    ],
    steps: [
      'Draw your shoulders down, then pull until your chin clears the bar.',
      'Pause briefly.',
      'Lower slowly to straight arms.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as you lower.',
    cues: ['Shoulders down first', 'No swinging'],
    mistakes: [
      CoachingMistake(
        mistake: 'You swing or kick.',
        question: 'Did your body stay still?',
        fix: 'Do fewer reps, or practice with a foot on a stable step.',
      ),
      CoachingMistake(
        mistake: 'The shoulders shrug at the start.',
        question:
            'Did you pull your shoulders down before bending your elbows?',
        fix: 'Practice that small shoulder pull on its own.',
      ),
      CoachingMistake(
        mistake: 'You drop to the bottom.',
        question: 'Did you lower with control?',
        fix: 'Count three seconds down, using a step if you need to.',
      ),
    ],
    startsWithLift: true,
  ),
  'Chin-Up': Coaching(
    rep: 'pull yourself up and lower back down.',
    setup: [
      'Check that the bar is secure.',
      'Grip it about shoulder-width apart with palms facing you.',
      'Hang with straight arms, using a step to reach if needed.',
    ],
    steps: [
      'Draw your shoulders down, then pull until your chin clears the bar.',
      'Pause briefly.',
      'Lower slowly to straight arms.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as you lower.',
    cues: ['Elbows to ribs', 'No swinging'],
    mistakes: [
      CoachingMistake(
        mistake: 'You swing or kick.',
        question: 'Did your body stay still?',
        fix: 'Do fewer reps, or use a stable step for help.',
      ),
      CoachingMistake(
        mistake: 'The chin juts to reach the bar.',
        question: 'Did your neck stay in a relaxed line?',
        fix: 'Stop where your form holds and use a step for help.',
      ),
      CoachingMistake(
        mistake: 'You drop to the bottom.',
        question: 'Did you lower with control?',
        fix: 'Count three seconds down.',
      ),
    ],
    startsWithLift: true,
  ),
  'Dead Hang': Coaching(
    setup: [
      'Check that the bar is secure.',
      'Use a stable step so you can reach it and get down easily.',
    ],
    steps: [
      'Grip the bar and let your arms straighten.',
      'Take your feet off gently while keeping your shoulders comfortable.',
      'Step down before your grip gives out.',
    ],
    breathing: 'Take slow, steady breaths.',
    cues: ['Firm grip', 'Step down early'],
    mistakes: [
      CoachingMistake(
        mistake: 'You hold until you fall.',
        question: 'Did you step down while still in control?',
        fix: 'End the hold sooner.',
      ),
      CoachingMistake(
        mistake: 'The body swings.',
        question: 'Did you stay still?',
        fix: 'Tighten your stomach and start gently from the step.',
      ),
      CoachingMistake(
        mistake: 'The shoulders hurt.',
        question: 'Did your shoulders feel comfortable?',
        fix:
            'Step down. Keep some weight on your feet next time, and stop if it hurts.',
      ),
    ],
  ),
  'Decline Push-Up': Coaching(
    rep: 'lower and push back up.',
    setup: [
      'Use a sturdy chair without wheels, braced against a wall.',
      'With hands on the floor, place your feet carefully on the seat.',
    ],
    steps: [
      'Lower your chest toward the floor with a straight body.',
      'Stop where you can stay straight.',
      'Push back up.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you push.',
    cues: ['One straight line', 'Elbows angled back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips sag.',
        question: 'Did your body stay in a straight line?',
        fix: 'Squeeze your stomach and glutes, or return to regular push-ups.',
      ),
      CoachingMistake(
        mistake: 'The chair moves.',
        question: 'Did the chair stay completely still?',
        fix: 'Stop and brace it better, or do push-ups on the floor.',
      ),
    ],
  ),
  'Doorframe Row': Coaching(
    rep: 'pull your chest to the frame and lower back.',
    setup: [
      'Check the doorframe and trim are solid and your fingers have a secure grip. Keep the door fixed open and out of the way.',
      'Stand close with your feet near the frame and lean back with straight arms.',
    ],
    steps: [
      'Pull your chest toward the frame.',
      'Squeeze your shoulder blades.',
      'Lower slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as you lower.',
    cues: ['Body straight', 'Secure grip'],
    mistakes: [
      CoachingMistake(
        mistake: 'The grip slips.',
        question: 'Did your grip feel secure the whole time?',
        fix: 'Stop. Stand more upright, or choose a different row.',
      ),
      CoachingMistake(
        mistake: 'The hips sag back.',
        question: 'Did your body stay in a straight line?',
        fix: 'Squeeze your glutes and stand more upright.',
      ),
    ],
    startsWithLift: true,
  ),
  'Inverted Row': Coaching(
    rep: 'pull yourself up and lower back down.',
    setup: [
      'Use only a heavy, sturdy table that cannot tip or slide with your weight. Test it gently, and skip this move if unsure.',
      'Lie under it and grip the edge, keeping your knees bent to make it easier.',
    ],
    steps: [
      'With a straight body, pull your chest toward the table edge.',
      'Pause.',
      'Lower slowly until your arms are straight.',
    ],
    breathing: 'Breathe out as you pull. Breathe in as you lower.',
    cues: ['Body straight', 'Table must not move'],
    mistakes: [
      CoachingMistake(
        mistake: 'The table shifts or lifts.',
        question: 'Did the table stay completely still?',
        fix: 'Stop at once and choose a different row.',
      ),
      CoachingMistake(
        mistake: 'The hips sag.',
        question: 'Did your body stay straight?',
        fix: 'Bend your knees and plant your feet flat.',
      ),
    ],
    startsWithLift: true,
  ),
  'Negative Pull-Up': Coaching(
    rep: 'one slow lowering. Climbing back up does not count.',
    setup: [
      'Check that the bar is secure and put a stable step below it.',
      'Grip the bar and use the step to bring your chin over it.',
    ],
    steps: [
      'Take your feet off the step.',
      'Lower yourself as slowly as you can until your arms are straight.',
      'Put your feet on the step and climb back up for the next one.',
    ],
    breathing: 'Breathe steadily as you lower.',
    cues: ['Lower slowly', 'Use the step to go up'],
    mistakes: [
      CoachingMistake(
        mistake: 'You drop quickly.',
        question: 'Did you control the whole way down?',
        fix: 'Keep one foot lightly on the step.',
      ),
      CoachingMistake(
        mistake: 'You try to pull back up from the bottom while tired.',
        question: 'Did you use the step to get back to the top?',
        fix: 'Reset with the step every rep.',
      ),
      CoachingMistake(
        mistake: 'The shoulders feel strained at the bottom.',
        question: 'Did your shoulders feel comfortable?',
        fix:
            'Put your feet down just before your arms are straight. Stop if it hurts.',
      ),
    ],
    timerOnly: true,
  ),
  'Bulgarian Split Squat': Coaching(
    rep: 'lower your back knee and rise.',
    setup: [
      'Brace a sturdy chair without wheels against a wall.',
      'Stand a long step in front of it and rest the top of your back foot on the seat. Hold a support if needed.',
    ],
    steps: [
      'Lower your back knee toward the floor.',
      'Go only as low as is comfortable.',
      'Drive through your front heel to rise.',
    ],
    breathing: 'Breathe in as you lower. Breathe out as you rise.',
    cues: ['Front foot does the work', 'Move slowly'],
    mistakes: [
      CoachingMistake(
        mistake: 'The front heel lifts.',
        question: 'Did your front heel stay down?',
        fix: 'Move your front foot farther forward.',
      ),
      CoachingMistake(
        mistake: 'The front knee caves inward.',
        question: 'Did your front knee stay in line with your toes?',
        fix: 'Set your feet a little wider and hold a support.',
      ),
      CoachingMistake(
        mistake: 'Balance breaks down.',
        question: 'Did you stay in control?',
        fix: 'Practice a split squat on the floor first.',
      ),
    ],
    oneSided: true,
  ),
};
