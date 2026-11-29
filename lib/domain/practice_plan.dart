import 'equipment_needs.dart';
import 'owned_equipment.dart';
import 'weight_units.dart';

const kPracticeReps = 5;
const kReadySeconds = 5;
const kTimerDefault = 30;
const kTimerMin = 10;
const kTimerMax = 120;
const kTimerStep = 5;

const _lowerSeconds = 3;
const _holdSeconds = 1;
const _liftSeconds = 1;

enum PracticeMode { paced, timer }

/// Only strength and core reps are paced; everything held or continuous is
/// timed.
PracticeMode practiceMode({
  required String role,
  required bool isHold,
  required bool timerOnly,
}) {
  final repBased = role == 'strength' || role == 'core';
  return repBased && !isHold && !timerOnly
      ? PracticeMode.paced
      : PracticeMode.timer;
}

enum PracticePhase { ready, lower, hold, lift, timed }

class PracticeStep {
  const PracticeStep(this.phase, this.seconds, [this.rep = 0]);

  final PracticePhase phase;
  final int seconds;

  /// 1-based rep number in paced steps, 0 otherwise.
  final int rep;

  @override
  bool operator ==(Object other) =>
      other is PracticeStep &&
      other.phase == phase &&
      other.seconds == seconds &&
      other.rep == rep;

  @override
  int get hashCode => Object.hash(phase, seconds, rep);

  @override
  String toString() => 'PracticeStep($phase, $seconds, $rep)';
}

/// One list of timed steps per side, each starting with a get-ready.
List<List<PracticeStep>> practiceScript({
  required PracticeMode mode,
  required bool oneSided,
  required bool startsWithLift,
  int timerSeconds = kTimerDefault,
}) {
  const ready = PracticeStep(PracticePhase.ready, kReadySeconds);
  List<PracticeStep> rep(int n) {
    final lower = PracticeStep(PracticePhase.lower, _lowerSeconds, n);
    final hold = PracticeStep(PracticePhase.hold, _holdSeconds, n);
    final lift = PracticeStep(PracticePhase.lift, _liftSeconds, n);
    return startsWithLift ? [lift, hold, lower] : [lower, hold, lift];
  }

  final side = switch (mode) {
    PracticeMode.paced => [
      ready,
      for (var n = 1; n <= kPracticeReps; n++) ...rep(n),
    ],
    PracticeMode.timer => [
      ready,
      PracticeStep(
        PracticePhase.timed,
        timerSeconds.clamp(kTimerMin, kTimerMax),
      ),
    ],
  };
  return [side, if (oneSided) side];
}

/// Position within one side's steps.
class PracticeCursor {
  const PracticeCursor(this.index, this.remaining);

  factory PracticeCursor.start(List<PracticeStep> steps) =>
      PracticeCursor(0, steps.first.seconds);

  final int index;
  final int remaining;

  /// One second later, or null when the side is done.
  PracticeCursor? tick(List<PracticeStep> steps) {
    if (remaining > 1) return PracticeCursor(index, remaining - 1);
    final next = index + 1;
    return next < steps.length
        ? PracticeCursor(next, steps[next].seconds)
        : null;
  }
}

/// What to load for practice, or null when the equipment carries no weight.
String? weightAdvice({
  required String equipment,
  required int requiredQty,
  required OwnedEquipment owned,
}) {
  switch (primaryEquipment(equipment)) {
    case 'dumbbells':
      final usable = [
        for (final e in owned.dumbbellsKg.entries)
          if (e.value >= requiredQty) e.key,
      ]..sort();
      if (usable.isEmpty) return 'Use your lightest load, or no weight.';
      final noun = requiredQty > 1 ? 'dumbbells' : 'dumbbell';
      return 'Use your ${formatWeight(usable.first, owned.unit)} $noun, '
          'or no weight.';
    case 'barbell' || 'ez curl bar' || 'trap bar':
      return 'Use the lightest load, or an empty bar.';
    case 'kettlebell':
      return 'Use your lightest kettlebell.';
    case 'medicine ball':
      return 'Use your lightest medicine ball.';
    case 'resistance bands':
      return 'Use your lightest band.';
    case 'cable machine' ||
        'smith machine' ||
        'leg press' ||
        'hack squat machine' ||
        'leg extension machine' ||
        'leg curl machine' ||
        'hip abductor machine' ||
        'hip adductor machine' ||
        'calf raise machine' ||
        'lat pulldown machine' ||
        'seated row machine' ||
        'chest press machine' ||
        'shoulder press machine' ||
        'pec deck':
      return 'Start with the lightest setting.';
    case 'assisted pull-up machine':
      // Here the lightest setting would be the hardest.
      return 'Start with plenty of assistance.';
    default:
      return null;
  }
}
