import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/database.dart';
import '../../domain/owned_equipment.dart';
import '../../domain/session_formula.dart';
import '../../domain/session_generator.dart';
import '../../domain/stat_engine.dart';
import '../../providers/database_provider.dart';
import '../../providers/stats_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/cyber_panel.dart';
import '../../widgets/equipment_picker.dart';

const _maxBlockCount = 6;

// Must match the keys of _totalByTime in session_formula.dart.
const _durations = ['15 min', '30 min', '45 min', '60 min+'];
const _fallbackDuration = '30 min';

const _roleLabels = {
  SessionRole.warmup: 'Warm-up',
  SessionRole.cardio: 'Cardio',
  SessionRole.strength: 'Strength',
  SessionRole.core: 'Core',
  SessionRole.mobility: 'Mobility',
};

/// Formula editor: starts from the profile-based suggestion, lets the user
/// adjust the blocks and equipment, then fills it into a reviewable draft.
class GenerateScreen extends ConsumerWidget {
  const GenerateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('New workout')),
      body: profile.when(
        data: (p) => p == null
            ? const Center(child: Text('Set up your profile first.'))
            : _FormulaEditor(profile: p),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load profile: $e')),
      ),
    );
  }
}

class _FormulaEditor extends ConsumerStatefulWidget {
  const _FormulaEditor({required this.profile});

  final UserProfileTableData profile;

  @override
  ConsumerState<_FormulaEditor> createState() => _FormulaEditorState();
}

class _FormulaEditorState extends ConsumerState<_FormulaEditor> {
  late String _time = _durations.contains(widget.profile.timePref)
      ? widget.profile.timePref
      : _fallbackDuration;
  late List<FormulaBlock> _blocks = _suggested();
  late OwnedEquipment _equipment =
      OwnedEquipment.decode(widget.profile.equipment);
  Map<String, int> get _available => _equipment.eligibilityCounts;
  late final FitnessLevel _level = levelFromProfile(widget.profile.level);

  List<FormulaBlock> _suggested() => List.of(
    defaultFormula(
      goal: widget.profile.goal,
      time: _time,
    ).blocks,
  );

  void _setCount(int index, int count) => setState(() {
    _blocks = List.of(
      _blocks,
    )..[index] = _blocks[index].copyWith(count: count.clamp(0, _maxBlockCount));
  });

  void _remove(int index) =>
      setState(() => _blocks = List.of(_blocks)..removeAt(index));

  void _reorder(int from, int to) => setState(() {
    final next = List.of(_blocks);
    final moved = next.removeAt(from);
    next.insert(to > from ? to - 1 : to, moved);
    _blocks = next;
  });

  Future<void> _addBlock() async {
    final role = await showModalBottomSheet<SessionRole>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final r in SessionRole.values)
              ListTile(
                title: Text(_roleLabels[r]!),
                onTap: () => Navigator.pop(sheetContext, r),
              ),
          ],
        ),
      ),
    );
    if (role == null) return;
    setState(() => _blocks = [..._blocks, FormulaBlock(role, 1)]);
  }

  Future<void> _generate() async {
    final formula = SessionFormula(_blocks);
    final pool = await ref.read(databaseProvider).exerciseDao.getAllExercises();
    final snapshot = ref.read(statsProvider).value;
    final fill = fillFormula(
      pool: pool,
      formula: formula,
      availableEquipment: _available,
      level: _level,
      weakness: snapshot != null && snapshot.hasHistory
          ? weaknessOf(snapshot.stats)
          : null,
    );
    if (!mounted) return;
    if (fill.exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No exercises match - try different blocks or equipment.',
          ),
        ),
      );
      return;
    }
    if (fill.unfilled.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${fill.unfilled.length} slot(s) could not be filled with your equipment.',
          ),
        ),
      );
    }
    context.push(
      '/generate/review',
      extra: GenerateDraft(
        exercises: fill.exercises,
        formula: formula,
        level: _level,
        availableEquipment: _available,
      ),
    );
  }

  // Expansion tiles styled like a CyberPanel. Not a CyberPanel itself: its
  // IntrinsicHeight mis-measures an animating ExpansionTile (overflow), and a
  // Material (not a DecoratedBox) is what keeps the tile's ink visible.
  Widget _section(Widget tile) => Material(
    color: AppPalette.card,
    shape: const Border(
      left: BorderSide(color: AppPalette.accent, width: 3),
      top: BorderSide(color: AppPalette.line),
      right: BorderSide(color: AppPalette.line),
      bottom: BorderSide(color: AppPalette.line),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: AppPalette.card),
        child: tile,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = _blocks.fold<int>(0, (sum, b) => sum + b.count);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CyberPanel(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('How long?', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final d in _durations)
                    ChoiceChip(
                      label: Text(d),
                      selected: _time == d,
                      selectedColor: AppPalette.accent.withValues(alpha: 0.2),
                      side: BorderSide(
                        color: _time == d ? AppPalette.accent : AppPalette.line,
                      ),
                      shape: const RoundedRectangleBorder(),
                      onSelected: (_) => setState(() {
                        _time = d;
                        _blocks = _suggested();
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Level: ${_level.name}',
                  style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: AppTheme.mono,
                      color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _section(ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('Edit blocks'),
          subtitle: Text('$total exercises'),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => setState(() => _blocks = _suggested()),
                child: const Text('Reset to suggested'),
              ),
            ),
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onReorder: _reorder,
              children: [
                for (var i = 0; i < _blocks.length; i++)
                  ListTile(
                    key: ObjectKey(_blocks[i]),
                    contentPadding: EdgeInsets.zero,
                    title: Text(_roleLabels[_blocks[i].role]!),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          tooltip: 'Fewer',
                          onPressed: _blocks[i].count > 0
                              ? () => _setCount(i, _blocks[i].count - 1)
                              : null,
                        ),
                        Text(
                          '${_blocks[i].count}',
                          style: theme.textTheme.titleMedium,
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          tooltip: 'More',
                          onPressed: _blocks[i].count < _maxBlockCount
                              ? () => _setCount(i, _blocks[i].count + 1)
                              : null,
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: 'Remove block',
                          onPressed: () => _remove(i),
                        ),
                        const SizedBox(width: 24), // room for the drag handle
                      ],
                    ),
                  ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _addBlock,
                icon: const Icon(Icons.add),
                label: const Text('Add block'),
              ),
            ),
          ],
        )),
        const SizedBox(height: 8),
        _section(ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('Equipment (this session only)'),
          subtitle: Text(
            _available.isEmpty ? 'Bodyweight only' : _available.keys.join(', '),
          ),
          children: [
            EquipmentPicker(
              initial: _equipment,
              onChanged: (next) => setState(() => _equipment = next),
            ),
          ],
        )),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: total > 0 ? _generate : null,
          child: const Text('Generate'),
        ),
      ],
    );
  }
}
