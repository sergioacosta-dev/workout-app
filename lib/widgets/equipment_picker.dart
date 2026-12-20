import 'package:flutter/material.dart';
import '../domain/dumbbell_suggestion.dart';
import '../domain/equipment_catalog.dart';
import '../domain/owned_equipment.dart';
import '../domain/weight_units.dart';
import '../theme/app_look.dart';

const _minQuantity = 1;
const _maxQuantity = 4;
const _dumbbells = 'Dumbbells';

/// Equipment selector: the built-in items by group, with a Full gym shortcut.
/// Dumbbells expand to a list of owned weights (kilograms stored, shown in the
/// chosen unit) with a count per weight; nothing else needs a count. Owns no
/// persistent state: every change is reported to [onChanged] so the parent is
/// the source of truth.
class EquipmentPicker extends StatefulWidget {
  final OwnedEquipment initial;
  final ValueChanged<OwnedEquipment> onChanged;

  const EquipmentPicker({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  @override
  State<EquipmentPicker> createState() => _EquipmentPickerState();
}

class _EquipmentPickerState extends State<EquipmentPicker> {
  late OwnedEquipment _owned = widget.initial;

  void _update(OwnedEquipment next) {
    setState(() => _owned = next);
    widget.onChanged(_owned);
  }

  bool _isSelected(String name) => name == _dumbbells
      ? _owned.hasDumbbellWeights || _owned.counts.containsKey(_dumbbells)
      : _owned.counts.containsKey(name);

  Future<void> _toggle(String name, bool selected) async {
    if (name == _dumbbells) {
      if (!selected && _owned.hasDumbbellWeights && !await _confirmRemoveWeights()) {
        return;
      }
      final counts = Map.of(_owned.counts)..remove(_dumbbells);
      if (selected) counts[_dumbbells] = _minQuantity;
      _update(_owned.copyWith(counts: counts, dumbbellsKg: const {}));
      return;
    }
    final counts = Map.of(_owned.counts);
    if (selected) {
      counts[name] = _minQuantity;
    } else {
      counts.remove(name);
    }
    _update(_owned.copyWith(counts: counts));
  }

  Future<bool> _confirmRemoveWeights() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove all dumbbell weights?'),
        content: const Text('You will need to add your weights again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    return ok == true && mounted;
  }

  void _setWeightCount(double kg, int count) {
    final next = Map.of(_owned.dumbbellsKg);
    next[kg] = count.clamp(_minQuantity, _maxQuantity);
    _update(_owned.copyWith(dumbbellsKg: next));
  }

  void _deleteWeight(double kg) {
    final next = Map.of(_owned.dumbbellsKg)..remove(kg);
    if (next.isEmpty) {
      // Back to "dumbbells, weights unknown" rather than silently unticking.
      _update(_owned.copyWith(
        counts: {..._owned.counts, _dumbbells: _minQuantity},
        dumbbellsKg: next,
      ));
    } else {
      _update(_owned.copyWith(dumbbellsKg: next));
    }
  }

  void _toast(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _addWeight() async {
    final controller = TextEditingController();
    final unit = _owned.unit;
    final text = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add dumbbell weight'),
        content: TextField(
          key: const ValueKey('weight-field'),
          controller: controller,
          autofocus: true,
          onTapOutside: (_) =>
              FocusManager.instance.primaryFocus?.unfocus(),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: 'Weight (${unit.name})'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (text == null || !mounted) return;
    final value = double.tryParse(text);
    if (value == null || !value.isFinite || value <= 0) {
      _toast('Enter a valid weight');
      return;
    }
    final kg = weightKey(toKg(value, unit));
    if (kg <= 0 || kg > kMaxWeightKg) {
      _toast('Enter a valid weight');
      return;
    }
    if (_owned.dumbbellsKg.keys
        .any((k) => (k - kg).abs() <= kWeightMatchTolerance)) {
      _toast('Already added');
      return;
    }
    final counts = Map.of(_owned.counts)..remove(_dumbbells);
    _update(_owned.copyWith(
      counts: counts,
      dumbbellsKg: {..._owned.dumbbellsKg, kg: _minQuantity},
    ));
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _unitToggle(),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: OutlinedButton.icon(
          onPressed: () => _update(withFullGym(_owned)),
          icon: const Icon(Icons.done_all),
          label: const Text('Full gym'),
        ),
      ),
      for (final (group, items) in kEquipmentGroups) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(group, style: Theme.of(context).textTheme.titleMedium),
        ),
        for (final name in items) ...[
          _buildRow(name),
          if (name == _dumbbells && _isSelected(_dumbbells)) _buildWeights(),
        ],
      ],
    ],
  );

  Widget _unitToggle() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Row(
      children: [
        const Expanded(child: Text('Weight unit (all places)')),
        SegmentedButton<WeightUnit>(
          segments: const [
            ButtonSegment(
              value: WeightUnit.lb,
              label: Text('lb', key: ValueKey('unit-lb')),
            ),
            ButtonSegment(
              value: WeightUnit.kg,
              label: Text('kg', key: ValueKey('unit-kg')),
            ),
          ],
          selected: {_owned.unit},
          onSelectionChanged: (s) => _update(_owned.copyWith(unit: s.first)),
        ),
      ],
    ),
  );

  Widget _buildWeights() {
    final weights = _owned.dumbbellsKg.keys.toList()..sort();
    final unit = _owned.unit;
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 8, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (weights.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Add your dumbbell weights'),
            ),
          for (final kg in weights) _weightRow(kg, unit),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.add),
            title: const Text('Add weight'),
            onTap: _addWeight,
          ),
        ],
      ),
    );
  }

  Widget _weightRow(double kg, WeightUnit unit) {
    final count = _owned.dumbbellsKg[kg]!;
    return Row(
      children: [
        Expanded(
          child: Text(
            formatWeight(kg, unit),
            style: TextStyle(fontFamily: context.look.labelFont),
          ),
        ),
        IconButton(
          key: ValueKey('weight-dec-$kg'),
          icon: const Icon(Icons.remove_circle_outline),
          onPressed:
              count > _minQuantity ? () => _setWeightCount(kg, count - 1) : null,
        ),
        Text('x$count',
            style: TextStyle(fontFamily: context.look.labelFont)),
        IconButton(
          key: ValueKey('weight-inc-$kg'),
          icon: const Icon(Icons.add_circle_outline),
          onPressed:
              count < _maxQuantity ? () => _setWeightCount(kg, count + 1) : null,
        ),
        IconButton(
          key: ValueKey('weight-delete-$kg'),
          tooltip: 'Remove ${formatWeight(kg, unit)}',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => _deleteWeight(kg),
        ),
      ],
    );
  }

  Widget _buildRow(String name) => CheckboxListTile(
    value: _isSelected(name),
    onChanged: (v) => _toggle(name, v ?? false),
    title: Text(name),
    controlAffinity: ListTileControlAffinity.leading,
  );
}
