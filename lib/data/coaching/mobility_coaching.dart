import '../../domain/coaching.dart';

const mobilityCoaching = <String, Coaching>{
  'Hip Flexor Stretch': Coaching(
    setup: [
      'Kneel on one knee, with padding under it if you like.',
      'Plant the other foot in front with that knee over the ankle.',
      'Hold something sturdy if you need balance.',
    ],
    steps: [
      'Tuck your hips under by squeezing the glute of the back leg.',
      'Shift forward a little until you feel a gentle stretch at the front of that hip.',
      'Hold still without bouncing.',
    ],
    breathing: 'Breathe slowly and relax a little with each breath out.',
    cues: ['Tuck your hips', 'Stay tall'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your lower back stay flat instead of arching?',
        fix: 'Tuck your hips under again and shift forward less.',
      ),
      CoachingMistake(
        mistake: 'The chest leans forward.',
        question: 'Did your chest stay upright?',
        fix: 'Stack your shoulders over your hips.',
      ),
      CoachingMistake(
        mistake: 'You push into pain.',
        question: 'Did the stretch stay gentle?',
        fix: 'Ease back until you feel mild tension only.',
      ),
    ],
    oneSided: true,
  ),
};
