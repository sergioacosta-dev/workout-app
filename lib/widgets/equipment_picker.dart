import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/database_provider.dart';
import '../providers/equipment_providers.dart';
import '../theme/app_theme.dart';

const _minQuantity = 1;
const _maxQuantity = 4;

/// Equipment selector: checkbox per item with an inline 1-4 quantity
/// stepper, plus a dialog to add custom equipment not in the preset list.
/// Owns no persistent selection state itself - every change is reported to
/// [onChanged] so the parent screen (Task 5) is the source of truth.
class EquipmentPicker extends ConsumerStatefulWidget {
  final Map<String, int> initialSelection;
  final ValueChanged<Map<String, int>> onChanged;

  const EquipmentPicker({
    super.key,
    required this.initialSelection,
    required this.onChanged,
  });

  @override
  ConsumerState<EquipmentPicker> createState() => _EquipmentPickerState();
}

class _EquipmentPickerState extends ConsumerState<EquipmentPicker> {
  late Map<String, int> _selection = Map.of(widget.initialSelection);

  void _update(Map<String, int> next) {
    setState(() => _selection = next);
    widget.onChanged(_selection);
  }

  void _toggle(String name, bool selected) {
    final next = Map.of(_selection);
    if (selected) {
      next[name] = _minQuantity;
    } else {
      next.remove(name);
    }
    _update(next);
  }

  void _setQuantity(String name, int quantity) {
    final clamped = quantity.clamp(_minQuantity, _maxQuantity);
    final next = Map.of(_selection);
    next[name] = clamped;
    _update(next);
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

    final next = Map.of(_selection);
    next[name] = _minQuantity;
    _update(next);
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
          for (final item in equipment) _buildRow(item.name),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('Add equipment'),
            onTap: _addCustomEquipment,
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String name) {
    final quantity = _selection[name];
    final isSelected = quantity != null;

    return CheckboxListTile(
      value: isSelected,
      onChanged: (v) => _toggle(name, v ?? false),
      title: Text(name),
      controlAffinity: ListTileControlAffinity.leading,
      // Stepper sits under the name (not beside it) so long names keep the
      // full row width instead of wrapping a word per line.
      subtitle: isSelected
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
