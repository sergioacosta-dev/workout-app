/// The training answers, in onboarding order. [label] is the short row name.
enum ProfileQuestion {
  goal('Goal', 'What is your goal?', [
    'Build muscle',
    'Lose weight',
    'Improve endurance',
    'Stay active',
    'Reduce stress',
    'Improve flexibility',
  ]),
  why('Why', 'Why are you working out?', [
    'General health',
    'Sport performance',
    'Aesthetic',
    'Rehabilitation',
    'Mental wellness',
    'Event prep',
  ]),
  level('Level', 'What is your fitness level?', [
    'Beginner',
    'Intermediate',
    'Advanced',
  ]),
  style('Style', 'What style do you prefer?', [
    'Weightlifting',
    'Cardio',
    'HIIT',
    'Yoga',
    'Stretching',
    'Mixed',
  ]),
  time('Session', 'How long per session?', [
    '15 min',
    '30 min',
    '45 min',
    '60 min+',
  ]);

  const ProfileQuestion(this.label, this.text, this.options);
  final String label;
  final String text;
  final List<String> options;
}
