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
  'Downward Dog': Coaching(
    setup: [
      'Start on all fours with hands slightly ahead of your shoulders.',
      'Spread your fingers and tuck your toes.',
    ],
    steps: [
      'Lift your hips up and back into an upside-down V.',
      'Bend your knees as much as you need to keep your back long.',
      'Let your heels move toward the floor without forcing them.',
    ],
    breathing: 'Breathe slowly and deeply.',
    cues: ['Hips up and back', 'Soft knees are fine'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay long?',
        fix: 'Bend your knees more.',
      ),
      CoachingMistake(
        mistake: 'The shoulders bunch by the ears.',
        question: 'Did your neck have room?',
        fix: 'Push the floor away and let your head hang relaxed.',
      ),
    ],
  ),
  'Child\'s Pose': Coaching(
    setup: [
      'Kneel with your big toes close together.',
      'Set your knees as wide as is comfortable.',
    ],
    steps: [
      'Sit your hips back toward your heels.',
      'Reach your arms forward.',
      'Rest your forehead down, or on a cushion.',
    ],
    breathing: 'Breathe slowly into your back.',
    cues: ['Relax your shoulders', 'Sink gently'],
    mistakes: [
      CoachingMistake(
        mistake: 'The knees feel squeezed.',
        question: 'Did your knees feel comfortable?',
        fix: 'Put a cushion between your hips and heels, or come out.',
      ),
      CoachingMistake(
        mistake: 'The shoulders stay tense.',
        question: 'Did your shoulders relax?',
        fix: 'Rest your arms by your sides instead.',
      ),
    ],
  ),
  'Warrior I': Coaching(
    setup: [
      'Step one foot well back and turn it out about 45 degrees.',
      'Point your front toes forward.',
    ],
    steps: [
      'Bend your front knee over your ankle.',
      'Turn your hips toward the front as far as is comfortable.',
      'Raise your arms overhead and hold.',
    ],
    breathing: 'Breathe slowly and steadily.',
    cues: ['Front knee over ankle', 'Chest tall'],
    mistakes: [
      CoachingMistake(
        mistake: 'The front knee caves inward.',
        question: 'Did your front knee point over your toes?',
        fix: 'Widen your stance sideways a little.',
      ),
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your ribs stay down?',
        fix: 'Tuck your hips and lower your arms a bit.',
      ),
    ],
    oneSided: true,
  ),
  'Warrior II': Coaching(
    setup: [
      'Take a wide stance.',
      'Turn your front foot out to the side and your back foot slightly in.',
    ],
    steps: [
      'Bend your front knee toward your ankle.',
      'Stretch your arms out level with the floor.',
      'Look over your front hand and hold.',
    ],
    breathing: 'Breathe slowly and steadily.',
    cues: ['Knee over toes', 'Shoulders relaxed'],
    mistakes: [
      CoachingMistake(
        mistake: 'The front knee falls inward.',
        question: 'Did your front knee stay in line with your toes?',
        fix: 'Press the knee outward and bend it less.',
      ),
      CoachingMistake(
        mistake: 'The torso leans over the front leg.',
        question: 'Did your shoulders stay over your hips?',
        fix: 'Shift your weight back to center.',
      ),
    ],
    oneSided: true,
  ),
  'Tree Pose': Coaching(
    setup: [
      'Stand tall near a wall for balance.',
      'Shift your weight onto one foot.',
    ],
    steps: [
      'Place your other foot on your inner calf or thigh, not on the knee.',
      'Bring your hands to your chest or overhead.',
      'Look at a still point and hold.',
    ],
    breathing: 'Breathe calmly.',
    cues: ['Foot off the knee', 'Eyes on one spot'],
    mistakes: [
      CoachingMistake(
        mistake: 'The foot presses on the knee.',
        question: 'Did your foot stay above or below your knee?',
        fix: 'Move it to your calf.',
      ),
      CoachingMistake(
        mistake: 'The standing hip juts out.',
        question: 'Did your hips stay level?',
        fix: 'Lower your foot, or rest your toes on the floor.',
      ),
    ],
    oneSided: true,
  ),
  'Seated Forward Fold': Coaching(
    setup: [
      'Sit with your legs straight ahead, knees soft.',
      'Sit on a folded towel if your back rounds.',
    ],
    steps: [
      'Lengthen your back.',
      'Hinge forward from your hips toward your feet.',
      'Stop at a gentle stretch and hold.',
    ],
    breathing: 'Breathe slowly and relax a little with each breath out.',
    cues: ['Hinge from hips', 'Long back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back curls to reach farther.',
        question: 'Did your back stay long?',
        fix: 'Stop sooner and bend your knees more.',
      ),
      CoachingMistake(
        mistake: 'You bounce toward your toes.',
        question: 'Did you hold still?',
        fix: 'Settle where the stretch is mild.',
      ),
    ],
  ),
  'Pigeon Pose': Coaching(
    setup: [
      'Start on all fours.',
      'Have a cushion ready for under your front hip.',
    ],
    steps: [
      'Bring one knee forward behind the same-side wrist, with the shin angled comfortably.',
      'Slide the other leg straight back.',
      'Stay upright or fold forward gently and hold.',
    ],
    breathing: 'Breathe slowly and let your hips relax.',
    cues: ['Front knee comfortable', 'Hips level'],
    mistakes: [
      CoachingMistake(
        mistake: 'The front knee hurts.',
        question: 'Did your knee feel completely comfortable?',
        fix: 'Come out, and use the Figure Four Stretch instead.',
      ),
      CoachingMistake(
        mistake: 'The hips roll to one side.',
        question: 'Did your hips stay level?',
        fix: 'Put a cushion under the front hip.',
      ),
    ],
    oneSided: true,
  ),
  'Bridge Pose': Coaching(
    setup: [
      'Lie on your back with knees bent and feet flat, hip-width apart.',
      'Rest your arms by your sides.',
    ],
    steps: [
      'Push through your feet to lift your hips.',
      'Clasp your hands underneath if comfortable.',
      'Hold, then lower slowly.',
    ],
    breathing: 'Breathe slowly and steadily.',
    cues: ['Knees over feet', 'Head stays still'],
    mistakes: [
      CoachingMistake(
        mistake: 'The knees splay outward.',
        question: 'Did your knees stay hip-width apart?',
        fix: 'Press through your big toes.',
      ),
      CoachingMistake(
        mistake: 'You turn your head while lifted.',
        question: 'Did your head stay still?',
        fix: 'Look straight up for the whole hold.',
      ),
      CoachingMistake(
        mistake: 'The lower back pinches.',
        question: 'Did your lower back feel comfortable?',
        fix: 'Lift lower and squeeze your glutes.',
      ),
    ],
  ),
  'Standing Quad Stretch': Coaching(
    setup: [
      'Stand tall next to a wall or chair for balance.',
      'Shift your weight onto one leg.',
    ],
    steps: [
      'Bend your other knee and hold that ankle behind you.',
      'Draw your heel toward your glute and tuck your hips.',
      'Hold with your knees close together.',
    ],
    breathing: 'Breathe slowly.',
    cues: ['Knees together', 'Tuck your hips'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your hips stay tucked?',
        fix: 'Pull less hard and squeeze your glute.',
      ),
      CoachingMistake(
        mistake: 'The knee drifts out to the side.',
        question: 'Did your knees stay close together?',
        fix: 'Hold your ankle and point your knee at the floor.',
      ),
    ],
    oneSided: true,
  ),
  'Seated Hamstring Stretch': Coaching(
    setup: [
      'Sit with one leg straight ahead.',
      'Bend the other so its foot rests near your inner thigh.',
    ],
    steps: [
      'Lengthen your back.',
      'Hinge forward over the straight leg until you feel a gentle stretch.',
      'Hold still.',
    ],
    breathing: 'Breathe slowly and relax into it.',
    cues: ['Hinge from hips', 'Gentle stretch'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds to reach the toes.',
        question: 'Did your back stay long?',
        fix: 'Reach only to your shin.',
      ),
      CoachingMistake(
        mistake: 'The knee is forced straight.',
        question: 'Did your leg feel relaxed?',
        fix: 'Bend the knee slightly.',
      ),
    ],
    oneSided: true,
  ),
  'Chest Opener': Coaching(
    setup: [
      'Stand tall with your feet hip-width apart.',
      'Reach your hands behind your back and clasp them, or hold a towel between them.',
    ],
    steps: [
      'Draw your shoulder blades together.',
      'Lift your chest and move your hands gently away from your back.',
      'Hold.',
    ],
    breathing: 'Breathe deeply into your chest.',
    cues: ['Shoulders down', 'Chest up'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your ribs stay down?',
        fix: 'Tighten your stomach and lift your hands less.',
      ),
      CoachingMistake(
        mistake: 'The chin pokes forward.',
        question: 'Did your neck stay long?',
        fix: 'Draw your chin gently back.',
      ),
    ],
  ),
  'Neck Side Stretch': Coaching(
    setup: [
      'Sit or stand tall with relaxed shoulders.',
      'Look straight ahead.',
    ],
    steps: [
      'Tilt one ear gently toward the same-side shoulder.',
      'Stop at a mild stretch.',
      'Hold, then lift your head slowly.',
    ],
    breathing: 'Breathe slowly and stay relaxed.',
    cues: ['Gentle tilt', 'Shoulders down'],
    mistakes: [
      CoachingMistake(
        mistake: 'You pull on your head.',
        question: 'Did you avoid pulling with your hand?',
        fix: 'Let the weight of your head do the work.',
      ),
      CoachingMistake(
        mistake: 'The opposite shoulder lifts.',
        question: 'Did both shoulders stay down?',
        fix: 'Reach that hand gently toward the floor.',
      ),
      CoachingMistake(
        mistake: 'You feel tingling, pain or dizziness.',
        question: 'Did it feel like a mild stretch only?',
        fix: 'Stop right away. If it continues, ask a qualified person.',
      ),
    ],
    oneSided: true,
  ),
  'Figure Four Stretch': Coaching(
    setup: [
      'Lie on your back with knees bent and feet flat.',
      'Cross one ankle over the opposite knee.',
    ],
    steps: [
      'Hold behind the thigh of your supporting leg.',
      'Draw it toward your chest until you feel a gentle hip stretch.',
      'Hold.',
    ],
    breathing: 'Breathe slowly.',
    cues: ['Head and shoulders down', 'Gentle pull'],
    mistakes: [
      CoachingMistake(
        mistake: 'The head and shoulders lift.',
        question: 'Did your head and shoulders stay on the floor?',
        fix: 'Loop a towel behind your thigh.',
      ),
      CoachingMistake(
        mistake: 'The crossed knee hurts.',
        question: 'Did your knee feel comfortable?',
        fix: 'Pull less, or come out. Stop if it hurts.',
      ),
    ],
    oneSided: true,
  ),
  'Thoracic Rotation': Coaching(
    setup: [
      'Sit cross-legged and tall, on a cushion if it helps.',
      'Place one hand behind your head.',
    ],
    steps: [
      'Turn your upper back toward the side of your raised elbow.',
      'Stop at a comfortable end point.',
      'Hold while your hips stay still.',
    ],
    breathing: 'Breathe out as you turn, then breathe slowly.',
    cues: ['Hips still', 'Sit tall'],
    mistakes: [
      CoachingMistake(
        mistake: 'The hips turn too.',
        question: 'Did your hips stay facing forward?',
        fix: 'Turn less far.',
      ),
      CoachingMistake(
        mistake: 'The hand pushes the head.',
        question: 'Did your neck stay relaxed?',
        fix: 'Cross your arm over your chest instead.',
      ),
    ],
    oneSided: true,
  ),
  'Cobra Pose': Coaching(
    setup: [
      'Lie face down with your legs straight.',
      'Place your hands under your shoulders.',
    ],
    steps: [
      'Press gently through your hands to lift your chest.',
      'Keep your hips down and elbows soft.',
      'Hold at a comfortable height.',
    ],
    breathing: 'Breathe slowly and steadily.',
    cues: ['Shoulders away from ears', 'Lift only as comfortable'],
    mistakes: [
      CoachingMistake(
        mistake: 'The shoulders shrug.',
        question: 'Did your shoulders stay away from your ears?',
        fix: 'Lower a little and draw them down.',
      ),
      CoachingMistake(
        mistake: 'The lower back pinches.',
        question: 'Did your lower back feel comfortable?',
        fix: 'Rest on your forearms instead. Stop if it hurts.',
      ),
    ],
  ),
  'Supine Twist': Coaching(
    setup: [
      'Lie on your back with knees bent.',
      'Stretch your arms out to the sides.',
    ],
    steps: [
      'Let both knees drop gently to one side.',
      'Look the other way if your neck likes it.',
      'Hold and relax.',
    ],
    breathing: 'Breathe slowly.',
    cues: ['Let gravity work', 'Shoulders heavy'],
    mistakes: [
      CoachingMistake(
        mistake: 'The opposite shoulder lifts high.',
        question: 'Did your shoulders stay relaxed on the floor?',
        fix: 'Put a cushion under your knees.',
      ),
      CoachingMistake(
        mistake: 'The knees are forced down.',
        question: 'Did you let your knees rest without pushing?',
        fix: 'Stop where the stretch is mild.',
      ),
    ],
    oneSided: true,
  ),
  'Happy Baby Pose': Coaching(
    setup: [
      'Lie on your back and draw your knees toward your chest.',
      'Hold the outsides of your feet, or the backs of your thighs.',
    ],
    steps: [
      'Open your knees toward your armpits.',
      'Keep your head and back resting down.',
      'Hold, rocking gently if comfortable.',
    ],
    breathing: 'Breathe slowly and deeply.',
    cues: ['Back stays down', 'Relax your hips'],
    mistakes: [
      CoachingMistake(
        mistake: 'The tailbone lifts far off the floor.',
        question: 'Did your back stay mostly down?',
        fix: 'Hold behind your thighs and pull less.',
      ),
      CoachingMistake(
        mistake: 'The neck and shoulders strain.',
        question: 'Did your neck stay relaxed?',
        fix: 'Loop a towel around each foot.',
      ),
    ],
  ),
  'Butterfly Stretch': Coaching(
    setup: [
      'Sit tall with the soles of your feet together.',
      'Let your knees fall open, with cushions under them if you like.',
    ],
    steps: [
      'Hold your ankles.',
      'Hinge forward gently from your hips.',
      'Hold at a mild stretch.',
    ],
    breathing: 'Breathe slowly and relax your hips.',
    cues: ['Long back', 'Knees relaxed'],
    mistakes: [
      CoachingMistake(
        mistake: 'The knees are pushed down.',
        question: 'Did you let your knees rest without pushing?',
        fix: 'Move your feet farther away and support your knees.',
      ),
      CoachingMistake(
        mistake: 'The back rounds.',
        question: 'Did your back stay long?',
        fix: 'Sit on a folded towel and fold less far.',
      ),
    ],
  ),
  'Calf Stretch': Coaching(
    setup: [
      'Face a solid wall and place your hands on it.',
      'Step one foot back with toes pointing forward.',
    ],
    steps: [
      'Press the back heel down.',
      'Bend your front knee until the back calf stretches gently.',
      'Hold still.',
    ],
    breathing: 'Breathe slowly.',
    cues: ['Heel down', 'Toes forward'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back heel lifts.',
        question: 'Did your back heel stay down?',
        fix: 'Shorten your step.',
      ),
      CoachingMistake(
        mistake: 'The back foot turns out.',
        question: 'Did your back toes point forward?',
        fix: 'Reset your foot before leaning in.',
      ),
    ],
    oneSided: true,
  ),
  'Deep Squat Hold': Coaching(
    setup: [
      'Stand with feet about shoulder-width apart, toes turned out.',
      'Stay near a sturdy post or frame you can hold.',
    ],
    steps: [
      'Sink into a squat as low as you can with your heels down.',
      'Press your elbows gently against your knees if comfortable.',
      'Hold with your chest up.',
    ],
    breathing: 'Breathe slowly and relax into it.',
    cues: ['Heels down', 'Chest up'],
    mistakes: [
      CoachingMistake(
        mistake: 'The heels lift.',
        question: 'Did your heels stay down?',
        fix: 'Hold a support, or stay higher.',
      ),
      CoachingMistake(
        mistake: 'The knees cave inward.',
        question: 'Did your knees stay in line with your toes?',
        fix: 'Widen your stance or sit less deep.',
      ),
      CoachingMistake(
        mistake: 'The knees hurt.',
        question: 'Did your knees feel comfortable?',
        fix: 'Come up and hold higher next time. Stop if it hurts.',
      ),
    ],
  ),
  'Frog Stretch': Coaching(
    setup: [
      'Start on all fours on a soft surface, with padding under your knees.',
      'Have your forearms ready to support you.',
    ],
    steps: [
      'Slide your knees apart a little at a time, feet turned out.',
      'Ease your hips back and lower onto your forearms.',
      'Hold well short of your limit.',
    ],
    breathing: 'Breathe slowly and let your inner thighs relax.',
    cues: ['Go slowly', 'Mild stretch only'],
    mistakes: [
      CoachingMistake(
        mistake: 'You drop quickly into the stretch.',
        question: 'Did you ease in gradually?',
        fix: 'Come up and slide your knees out in small steps.',
      ),
      CoachingMistake(
        mistake: 'The inner thighs or knees hurt.',
        question: 'Did it feel like a mild stretch only?',
        fix:
            'Bring your knees closer together and come out slowly. Stop if it hurts.',
      ),
    ],
  ),
  'Side-Lying Quad Stretch': Coaching(
    setup: [
      'Lie on your side with your head resting on your arm.',
      'Bend the bottom knee a little for balance.',
    ],
    steps: [
      'Bend your top knee and hold that ankle or foot.',
      'Draw your heel gently toward your glute.',
      'Keep your knees close and hold still.',
      'Switch sides.',
    ],
    breathing: 'Breathe slowly and soften the front of the thigh as you breathe out.',
    cues: ['Knees together', 'Hips forward'],
    mistakes: [
      CoachingMistake(
        mistake: 'The lower back arches.',
        question: 'Did your lower back stay flat?',
        fix: 'Tuck your hips under and pull the heel less.',
      ),
      CoachingMistake(
        mistake: 'The top knee drifts forward.',
        question: 'Did your knees stay in line?',
        fix: 'Bring the top knee back beside the bottom one.',
      ),
    ],
  ),
  'Standing Forward Fold': Coaching(
    setup: [
      'Stand with your feet hip-width apart.',
      'Keep a soft bend in your knees.',
    ],
    steps: [
      'Hinge at your hips and fold forward.',
      'Let your head and arms hang.',
      'Hold without bouncing.',
      'Roll up slowly.',
    ],
    breathing: 'Take long breaths out and let yourself sink a little each time.',
    cues: ['Soft knees', 'Heavy head'],
    mistakes: [
      CoachingMistake(
        mistake: 'The knees lock.',
        question: 'Did your knees stay soft?',
        fix: 'Bend them more until your back relaxes.',
      ),
      CoachingMistake(
        mistake: 'You stand up too fast.',
        question: 'Did you come up slowly?',
        fix: 'Roll up one bit at a time and pause if dizzy.',
      ),
    ],
  ),
  'Kneeling Hamstring Stretch': Coaching(
    setup: [
      'Kneel on one knee, with padding under it if you like.',
      'Straighten the other leg in front with the heel on the floor.',
      'Rest your hands beside the front leg or on your hips.',
    ],
    steps: [
      'Shift your hips back a little.',
      'Hinge forward with a long back until the back of the thigh stretches.',
      'Hold still.',
      'Switch sides.',
    ],
    breathing: 'Breathe slowly and ease a little further only as you breathe out.',
    cues: ['Long back', 'Hips back'],
    mistakes: [
      CoachingMistake(
        mistake: 'The back rounds to reach further.',
        question: 'Did your back stay long?',
        fix: 'Lift your chest and hinge less.',
      ),
      CoachingMistake(
        mistake: 'The front knee locks hard.',
        question: 'Did the front leg stay comfortable?',
        fix: 'Keep a slight bend in that knee.',
      ),
    ],
  ),
};
