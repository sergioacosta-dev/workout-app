import 'dart:convert';

import 'owned_equipment.dart';

/// Profile equipment is stored as a JSON object of name -> quantity (see
/// [OwnedEquipment] for the dumbbell-weights extension).
String encodeEquipment(Map<String, int> equipment) => jsonEncode(equipment);

/// Tolerant decode into the name -> quantity map the generator uses.
Map<String, int> decodeEquipment(String raw) =>
    OwnedEquipment.decode(raw).eligibilityCounts;
