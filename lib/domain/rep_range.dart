/// A rep target shown as a range (target -2 to +2, never below 1) so the user
/// can log what they actually did instead of chasing one number.
({int min, int max}) repRange(int target) =>
    (min: target - 2 < 1 ? 1 : target - 2, max: target + 2);

/// "8–12" (en dash).
String formatRepRange(int target) {
  final r = repRange(target);
  return '${r.min}–${r.max}';
}
