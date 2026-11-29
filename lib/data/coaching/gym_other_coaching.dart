import '../../domain/coaching.dart';

const gymOtherCoaching = <String, Coaching>{
  'Treadmill Walk or Jog': Coaching(
    setup: [
      'Stand on the side rails and clip the safety key to your clothing.',
      'Start the belt slowly, then step on.',
    ],
    steps: [
      'Walk for the first minute.',
      'Raise the speed to a pace you could still talk at.',
      'Stay near the middle of the belt, looking ahead.',
      'Slow to a walk before you stop the belt.',
    ],
    breathing: 'Breathe steadily. If you cannot talk, slow down.',
    cues: ['Talking pace', 'Look ahead'],
    timerOnly: true,
    mistakes: [
      CoachingMistake(
        mistake: 'Holding the rails the whole time.',
        question: 'Did you move with your arms swinging freely?',
        fix: 'Slow the belt until you can let go of the rails.',
      ),
      CoachingMistake(
        mistake: 'Stepping off while the belt is still moving.',
        question: 'Did you stop the belt before getting off?',
        fix: 'Slow down, stop the belt, then step off.',
      ),
    ],
  ),
  'Kneeling Ab Wheel Rollout': Coaching(
    rep: 'roll the wheel out and pull it back.',
    setup: [
      'Kneel on a folded mat or pad.',
      'Hold the handles under your shoulders, arms straight.',
      'Tuck your hips slightly and tighten your stomach.',
    ],
    steps: [
      'Roll forward slowly, moving hips and shoulders together.',
      'Stop before your lower back starts to sag.',
      'Pull back with your stomach to the start.',
    ],
    breathing: 'Breathe in as you roll out. Breathe out as you pull back.',
    cues: ['Short range is fine', 'No sagging back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your lower back stay still, with no pinching?',
        fix: 'Roll out a shorter distance, or toward a wall that stops you.',
      ),
      CoachingMistake(
        mistake: 'The hips stay back and only the arms reach.',
        question: 'Did your hips move forward with the wheel?',
        fix: 'Let your hips travel with your shoulders.',
      ),
    ],
  ),
  'Foam Roll Quads': Coaching(
    setup: [
      'Lie face down, resting on your forearms.',
      'Place the roller under the front of your thighs.',
    ],
    steps: [
      'Roll slowly from just below your hips to just above your knees.',
      'Pause for a few breaths on a tight spot.',
      'Keep going slowly until the time is up.',
    ],
    breathing: 'Breathe slowly and let your thighs relax.',
    cues: ['Slow rolls', 'Never on the knee'],
    timerOnly: true,
    mistakes: [
      CoachingMistake(
        mistake: 'Rolling quickly back and forth.',
        question: 'Did you move slowly enough to relax?',
        fix: 'Take a few seconds for each pass.',
      ),
      CoachingMistake(
        mistake: 'Rolling over the knee or onto sharp pain.',
        question: 'Did you stay on muscle without sharp pain?',
        fix: 'Stop above the knee, and put more weight on your arms.',
      ),
    ],
  ),
};
