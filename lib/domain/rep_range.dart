/// A rep target shown as a range (target -2 to +2, never below 1) so the user
/// can log what they actually did instead of chasing one number.
({int min, int max}) repRange(int target) =>
    (min: target - 2 < 1 ? 1 : target - 2, max: target + 2);

/// "3 x 8–12 reps", "2 x 30s" for a timed move, or just "3 sets" when the
/// move has neither reps nor a duration.
String prescriptionText(int sets, int? reps, int? durationSec) {
  if (durationSec != null) return '$sets x ${formatDuration(durationSec)}';
  if (reps != null) return '$sets x ${formatRepRange(reps)} reps';
  return sets == 1 ? '1 set' : '$sets sets';
}

/// Whole minutes from two minutes up ("12 min"), otherwise seconds ("60s").
String formatDuration(int seconds) => seconds >= 120 && seconds % 60 == 0
    ? '${seconds ~/ 60} min'
    : '${seconds}s';

/// "8–12" (en dash).
String formatRepRange(int target) {
  final r = repRange(target);
  return '${r.min}–${r.max}';
}
