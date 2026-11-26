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
};
