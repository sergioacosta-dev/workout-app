/// Pure formula model: a session recipe of role blocks, built from the
/// user's goal and session time. No DB or Flutter dependency.
enum SessionRole { warmup, cardio, strength, core, mobility }

enum FitnessLevel { beginner, intermediate, advanced }

/// Parses the profile's level answer; anything unknown is beginner.
FitnessLevel levelFromProfile(String raw) {
  final lower = raw.trim().toLowerCase();
  for (final l in FitnessLevel.values) {
    if (l.name == lower) return l;
  }
  return FitnessLevel.beginner;
}

/// Ready-made workout types. [weights] is the share of the main block per
/// role (cardio, strength, core, mobility); null means "use the goal's".
enum WorkoutType {
  forYou('For you', null),
  strength('Strength', [0, 1, 0, 0]),
  fullBody('Full body', [.15, .55, .15, .15]),
  upperBody('Upper body', [0, .75, .1, .15]),
  lowerBody('Lower body', [0, .75, .1, .15]),
  // Core and Cardio stay at 7 or fewer in a 60 min session: that is all a
  // beginner without equipment has.
  core('Core', [.2, 0, .58, .22]),
  cardio('Cardio', [.58, 0, .22, .2]),
  stretch('Flexibility', [0, 0, 0, 1]),
  // Off-day stretching by body spot; see the generator for how it fills.
  recovery('Recovery', [0, 0, 0, 1]);

  const WorkoutType(this.label, this.weights);

  final String label;
  final List<double>? weights;
}

/// Muscles a session's strength moves can be narrowed to, matched against an
/// exercise's primary muscle tag. None picked means all the type covers.
enum MuscleTarget {
  chest('Chest', {'chest'}),
  back('Back', {'back', 'lats', 'thoracic spine'}),
  shoulders('Shoulders', {'shoulders'}),
  biceps('Biceps', {'biceps'}),
  triceps('Triceps', {'triceps'}),
  arms('Arms', {'biceps', 'triceps', 'forearms'}),
  quads('Quads', {'quads'}),
  hamstrings('Hamstrings', {'hamstrings'}),
  glutes('Glutes', {'glutes', 'piriformis'}),
  calves('Calves', {'calves', 'ankles'}),
  legs('Legs', {'quads', 'hamstrings', 'glutes', 'calves', 'adductors'}),
  neckShoulders('Neck & shoulders', {'neck', 'shoulders'}),
  lowerBack('Lower back', {'lower back'}),
  hips('Hips', {'hips', 'hip flexors', 'adductors'});

  const MuscleTarget(this.label, this.muscles);

  final String label;
  final Set<String> muscles;
}

/// The targets offered for a type; empty hides the choice.
List<MuscleTarget> targetsFor(WorkoutType type) => switch (type) {
  WorkoutType.upperBody => const [
    MuscleTarget.chest,
    MuscleTarget.back,
    MuscleTarget.shoulders,
    MuscleTarget.biceps,
    MuscleTarget.triceps,
  ],
  WorkoutType.lowerBody => const [
    MuscleTarget.quads,
    MuscleTarget.hamstrings,
    MuscleTarget.glutes,
    MuscleTarget.calves,
  ],
  WorkoutType.strength || WorkoutType.fullBody => const [
    MuscleTarget.chest,
    MuscleTarget.back,
    MuscleTarget.shoulders,
    MuscleTarget.arms,
    MuscleTarget.legs,
  ],
  WorkoutType.recovery => const [
    MuscleTarget.neckShoulders,
    MuscleTarget.chest,
    MuscleTarget.back,
    MuscleTarget.lowerBack,
    MuscleTarget.hips,
    MuscleTarget.glutes,
    MuscleTarget.hamstrings,
    MuscleTarget.quads,
    MuscleTarget.calves,
  ],
  _ => const [],
};

/// One-tap Upper body combinations.
const upperPresets = {
  'Push': {MuscleTarget.chest, MuscleTarget.shoulders, MuscleTarget.triceps},
  'Pull': {MuscleTarget.back, MuscleTarget.biceps},
};

/// What a targeted session is called: "Push", or "Chest + Back".
String targetsName(Set<MuscleTarget> targets) {
  for (final p in upperPresets.entries) {
    if (targets.length == p.value.length && targets.containsAll(p.value)) {
      return p.key;
    }
  }
  return targets.map((t) => t.label).join(' + ');
}

/// The type a new workout starts on, from the profile's style answer. There is
/// no HIIT type, so HIIT starts on Cardio.
WorkoutType typeForStyle(String style) => switch (style.trim().toLowerCase()) {
  'weightlifting' => WorkoutType.strength,
  'cardio' || 'hiit' => WorkoutType.cardio,
  'yoga' || 'stretching' => WorkoutType.stretch,
  _ => WorkoutType.forYou,
};

class FormulaBlock {
  const FormulaBlock(this.role, this.count);

  final SessionRole role;
  final int count;

  FormulaBlock copyWith({SessionRole? role, int? count}) =>
      FormulaBlock(role ?? this.role, count ?? this.count);
}

class SessionFormula {
  const SessionFormula(this.blocks);

  final List<FormulaBlock> blocks;

  int get totalCount => blocks.fold(0, (sum, b) => sum + b.count);
}

const _defaultTotal = 7;
const _totalByTime = {'15 min': 4, '30 min': 7, '45 min': 10, '60 min+': 13};
const _warmupMinTotal = 7;

/// Share of the main (non-warm-up) block per role, in apportionment order.
const _mainRoles = [
  SessionRole.cardio,
  SessionRole.strength,
  SessionRole.core,
  SessionRole.mobility,
];
const _weightsByGoal = {
  'Build muscle': [.2, .5, .2, .1],
  'Lose weight': [.45, .3, .15, .1],
  'Improve endurance': [.55, .2, .15, .1],
  'Stay active': [.3, .3, .2, .2],
  'Reduce stress': [.2, .1, .2, .5],
  'Improve flexibility': [.1, .1, .2, .6],
};

SessionFormula defaultFormula({
  required String goal,
  required String time,
  WorkoutType type = WorkoutType.forYou,
}) {
  final total = _totalByTime[time] ?? _defaultTotal;
  // Recovery stays calm from the first move.
  final warmup =
      total >= _warmupMinTotal && type != WorkoutType.recovery ? 1 : 0;
  final main = total - warmup;
  final weights =
      type.weights ?? _weightsByGoal[goal] ?? _weightsByGoal['Stay active']!;

  // Largest-remainder apportionment so counts always sum to [main].
  final raw = [for (final w in weights) w * main];
  final counts = [for (final r in raw) r.floor()];
  final order = List.generate(raw.length, (i) => i)
    ..sort((a, b) {
      final byFraction =
          (raw[b] - counts[b]).compareTo(raw[a] - counts[a]);
      return byFraction != 0 ? byFraction : a.compareTo(b);
    });
  var leftover = main - counts.fold(0, (s, c) => s + c);
  for (final i in order) {
    if (leftover == 0) break;
    counts[i]++;
    leftover--;
  }

  return SessionFormula([
    if (warmup > 0) FormulaBlock(SessionRole.warmup, warmup),
    for (var i = 0; i < _mainRoles.length; i++)
      if (counts[i] > 0) FormulaBlock(_mainRoles[i], counts[i]),
  ]);
}
