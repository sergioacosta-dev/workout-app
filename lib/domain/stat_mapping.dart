import '../data/database.dart';

enum StatKind { push, pull, legs, core, stam, flex }

const _roleStat = {
  'cardio': StatKind.stam,
  'mobility': StatKind.flex,
  'core': StatKind.core,
};

const _p = StatKind.push, _u = StatKind.pull, _l = StatKind.legs;

/// Stats each muscle tag feeds; a tag's weight is split evenly across them.
const _tagStats = {
  'chest': [_p],
  'shoulders': [_p],
  'triceps': [_p],
  'back': [_u],
  'lats': [_u],
  'biceps': [_u],
  'forearms': [_u],
  'quads': [_l],
  'glutes': [_l],
  'hamstrings': [_l],
  'calves': [_l],
  'legs': [_l],
  'hips': [_l],
  'adductors': [_l],
  'hip flexors': [_l],
  'lower back': [StatKind.core],
  'core': [StatKind.core],
  'abs': [StatKind.core],
  'full body': [_p, _u, _l],
};

/// Sitting is part of a ritual but trains no stat. Without this, a few minutes
/// of it as a mobility hold reads as near-maximum flexibility.
const _noStats = {'Seated Breathing', 'Seated Stillness'};

/// Share of an exercise's effort going to each stat; sums to 1.0, or empty
/// when nothing maps. Role decides first (cardio/mobility/core); strength and
/// warmup split evenly across their mapped muscle tags.
Map<StatKind, double> statWeights(ExercisesTableData e) {
  if (_noStats.contains(e.name)) return {};
  final byRole = _roleStat[e.role];
  if (byRole != null) return {byRole: 1.0};

  final tags = [
    for (final t in e.muscleGroups.split(','))
      if (_tagStats.containsKey(t.trim().toLowerCase()))
        _tagStats[t.trim().toLowerCase()]!,
  ];
  if (tags.isEmpty) return {};

  final out = <StatKind, double>{};
  for (final stats in tags) {
    for (final s in stats) {
      out[s] = (out[s] ?? 0) + 1 / (tags.length * stats.length);
    }
  }
  return out;
}
