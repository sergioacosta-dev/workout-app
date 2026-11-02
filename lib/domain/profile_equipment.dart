import 'dart:convert';

/// Profile equipment is stored as a JSON object of name -> quantity.
String encodeEquipment(Map<String, int> equipment) => jsonEncode(equipment);

/// Tolerant decode: legacy values ('None', 'Dumbbells'), empty or malformed
/// input all mean "no equipment"; entries that are not an int >= 1 are dropped.
Map<String, int> decodeEquipment(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return const {};
    return {
      for (final e in decoded.entries)
        if (e.key is String && e.value is int && (e.value as int) >= 1)
          e.key as String: e.value as int,
    };
  } on FormatException {
    return const {};
  }
}
