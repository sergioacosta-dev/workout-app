import 'equipment_eligibility.dart';
import 'dart:convert';

import 'weight_units.dart';

const _dumbbells = 'Dumbbells';
const _unitKey = '_unit';

/// What the user owns. Dumbbells may carry per-weight counts (kilograms ->
/// count); an integer "Dumbbells" in [counts] is the legacy form meaning the
/// weights are unknown. Stored as JSON text in the profile's equipment field.
class OwnedEquipment {
  const OwnedEquipment({
    this.counts = const {},
    this.dumbbellsKg = const {},
    this.unit = WeightUnit.lb,
  });

  final Map<String, int> counts;
  final Map<double, int> dumbbellsKg;
  final WeightUnit unit;

  bool get hasDumbbellWeights => dumbbellsKg.isNotEmpty;

  /// name -> quantity as the workout generator expects. With weights, the
  /// dumbbell quantity is the most owned at any single weight, so a
  /// two-dumbbell exercise needs a real pair.
  Map<String, int> get eligibilityCounts {
    final out = Map.of(counts);
    if (dumbbellsKg.isNotEmpty) {
      out[_dumbbells] = dumbbellsKg.values.reduce((a, b) => a > b ? a : b);
      for (final carry in kCarryMinKg.entries) {
        out[carryKey(carry.key)] = dumbbellsKg.entries
            .where((e) => e.key >= carry.value)
            .fold(0, (most, e) => e.value > most ? e.value : most);
      }
    }
    return out;
  }

  OwnedEquipment copyWith({
    Map<String, int>? counts,
    Map<double, int>? dumbbellsKg,
    WeightUnit? unit,
  }) => OwnedEquipment(
    counts: counts ?? this.counts,
    dumbbellsKg: dumbbellsKg ?? this.dumbbellsKg,
    unit: unit ?? this.unit,
  );

  String encode() {
    final out = <String, Object>{
      for (final e in counts.entries)
        if (!(dumbbellsKg.isNotEmpty && e.key == _dumbbells)) e.key: e.value,
    };
    if (dumbbellsKg.isNotEmpty) {
      out[_dumbbells] = {
        for (final e in dumbbellsKg.entries) weightKey(e.key).toString(): e.value,
      };
    }
    out[_unitKey] = unit.name;
    return jsonEncode(out);
  }

  /// Tolerant decode: legacy values ('None'), empty or malformed input all
  /// mean "no equipment"; entries that are not an int >= 1 are dropped.
  factory OwnedEquipment.decode(String raw) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return const OwnedEquipment();
    }
    if (decoded is! Map) return const OwnedEquipment();

    final counts = <String, int>{};
    final weights = <double, int>{};
    var unit = WeightUnit.lb;
    for (final e in decoded.entries) {
      final key = e.key;
      final value = e.value;
      if (key is! String) continue;
      if (key == _unitKey) {
        if (value == 'kg') unit = WeightUnit.kg;
        continue;
      }
      if (key == _dumbbells && value is Map) {
        for (final w in value.entries) {
          final kg = w.key is String ? double.tryParse(w.key as String) : null;
          final n = w.value;
          if (kg != null && kg.isFinite && kg > 0 && n is int && n >= 1) {
            weights[weightKey(kg)] = n;
          }
        }
        continue;
      }
      if (value is int && value >= 1) counts[key] = value;
    }
    if (weights.isNotEmpty) counts.remove(_dumbbells);
    return OwnedEquipment(counts: counts, dumbbellsKg: weights, unit: unit);
  }
}
