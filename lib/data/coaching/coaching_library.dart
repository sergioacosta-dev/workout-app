import '../../domain/coaching.dart';
import 'cardio_coaching.dart';
import 'core_coaching.dart';
import 'mobility_coaching.dart';
import 'strength_bodyweight_coaching.dart';
import 'strength_dumbbell_coaching.dart';
import 'strength_equipment_coaching.dart';
import 'strength_lower_coaching.dart';
import 'strength_support_coaching.dart';
import 'warmup_coaching.dart';

/// Form coaching keyed by exact preset name. Shipped with the app, so no
/// database change; a test guards the names against drift.
const Map<String, Coaching> kCoaching = {
  ...strengthDumbbellCoaching,
  ...strengthBodyweightCoaching,
  ...strengthLowerCoaching,
  ...strengthSupportCoaching,
  ...strengthEquipmentCoaching,
  ...coreCoaching,
  ...mobilityCoaching,
  ...cardioCoaching,
  ...warmupCoaching,
};
