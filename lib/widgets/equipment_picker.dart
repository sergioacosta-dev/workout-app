import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/dumbbell_suggestion.dart';
import '../domain/owned_equipment.dart';
import '../domain/weight_units.dart';
import '../providers/database_provider.dart';
import '../providers/equipment_providers.dart';
import '../theme/app_theme.dart';

const _minQuantity = 1;
const _maxQuantity = 4;
const _dumbbells = 'Dumbbells';

/// Equipment selector: checkbox per item with an inline 1-4 quantity
/// stepper, plus a dialog to add custom equipment not in the preset list.
/// Dumbbells instead expand to a list of owned weights (kilograms stored,
/// shown in the chosen unit) with a count per weight. Owns no persistent
/// state: every change is reported to [onChanged] so the parent is the
/// source of truth.
class EquipmentPicker extends ConsumerStatefulWidget {
  final OwnedEquipment initial;
  final ValueChanged<OwnedEquipment> onChanged;

  const EquipmentPicker({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  @override
  ConsumerState<EquipmentPicker> createState() => _EquipmentPickerState();
}

class _EquipmentPickerState extends ConsumerState<EquipmentPicker> {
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

  void _setQuantity(String name, int quantity) {
    final counts = Map.of(_owned.counts);
    counts[name] = quantity.clamp(_minQuantity, _maxQuantity);
    _update(_owned.copyWith(counts: counts));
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

  Future<void> _addCustomEquipment() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add equipment'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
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
    if (name == null || name.isEmpty) return;

    await ref.read(databaseProvider).equipmentDao.addCustomEquipment(name);
    ref.invalidate(equipmentListProvider);

    _update(_owned.copyWith(counts: {..._owned.counts, name: _minQuantity}));
  }

  @override
  Widget build(BuildContext context) {
    final equipmentAsync = ref.watch(equipmentListProvider);

    return equipmentAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) =>
          Center(child: Text('Failed to load equipment: $error')),
      data: (equipment) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _unitToggle(),
          for (final item in equipment) ...[
            _buildRow(item.name),
            if (item.name == _dumbbells && _isSelected(_dumbbells))
              _buildWeights(),
          ],
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('Add equipment'),
            onTap: _addCustomEquipment,
          ),
        ],
      ),
    );
  }

  Widget _unitToggle() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Row(
      children: [
        const Expanded(child: Text('Weight unit')),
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
            style: const TextStyle(fontFamily: AppTheme.mono),
          ),
        ),
        IconButton(
          key: ValueKey('weight-dec-$kg'),
          icon: const Icon(Icons.remove_circle_outline),
          onPressed:
              count > _minQuantity ? () => _setWeightCount(kg, count - 1) : null,
        ),
        Text('x$count', style: const TextStyle(fontFamily: AppTheme.mono)),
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

  Widget _buildRow(String name) {
    final isSelected = _isSelected(name);
    final quantity = _owned.counts[name];
    final showStepper = isSelected && name != _dumbbells && quantity != null;

    return CheckboxListTile(
      value: isSelected,
      onChanged: (v) => _toggle(name, v ?? false),
      title: Text(name),
      controlAffinity: ListTileControlAffinity.leading,
      // Stepper sits under the name (not beside it) so long names keep the
      // full row width instead of wrapping a word per line.
      subtitle: showStepper
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: quantity > _minQuantity
                      ? () => _setQuantity(name, quantity - 1)
                      : null,
                ),
                Text(
                  '$quantity',
                  style: const TextStyle(fontFamily: AppTheme.mono),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: quantity < _maxQuantity
                      ? () => _setQuantity(name, quantity + 1)
                      : null,
                ),
              ],
            )
          : null,
    );
  }
}
