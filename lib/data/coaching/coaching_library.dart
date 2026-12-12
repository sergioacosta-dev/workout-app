import '../../domain/coaching.dart';
import 'cardio_coaching.dart';
import 'core_coaching.dart';
import 'gym_dumbbell_coaching.dart';
import 'gym_barbell_coaching.dart';
import 'gym_cable_coaching.dart';
import 'gym_machine_coaching.dart';
import 'gym_gear_coaching.dart';
import 'gym_other_coaching.dart';
import 'gym_strength_coaching.dart';
import 'mobility_coaching.dart';
import 'shaolin_coaching.dart';
import 'strength_accessory_coaching.dart';
import 'strength_bodyweight_coaching.dart';
import 'strength_dumbbell_coaching.dart';
import 'strength_equipment_coaching.dart';
import 'strength_lower_coaching.dart';
import 'strength_support_coaching.dart';
import 'stretch_upper_coaching.dart';
import 'warmup_coaching.dart';

/// Form coaching keyed by exact preset name. Shipped with the app, so no
/// database change; a test guards the names against drift.
const Map<String, Coaching> kCoaching = {
  ...strengthDumbbellCoaching,
  ...strengthBodyweightCoaching,
  ...strengthLowerCoaching,
  ...strengthSupportCoaching,
  ...strengthAccessoryCoaching,
  ...stretchUpperCoaching,
  ...strengthEquipmentCoaching,
  ...coreCoaching,
  ...mobilityCoaching,
  ...cardioCoaching,
  ...warmupCoaching,
  ...gymStrengthCoaching,
  ...gymOtherCoaching,
  ...gymDumbbellCoaching,
  ...gymBarbellCoaching,
  ...gymCableCoaching,
  ...gymMachineCoaching,
  ...gymGearCoaching,
  ...shaolinCoaching,
};
