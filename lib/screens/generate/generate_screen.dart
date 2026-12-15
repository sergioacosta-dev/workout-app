import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/daos/place_dao.dart';
import '../../data/database.dart';
import '../../domain/owned_equipment.dart';
import '../../domain/session_formula.dart';
import '../../domain/session_generator.dart';
import '../../domain/stat_engine.dart';
import '../../providers/database_provider.dart';
import '../../providers/place_providers.dart';
import '../../providers/stats_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';
import '../../widgets/equipment_picker.dart';

// A 60 min Flexibility session is one block of 12.
const _maxBlockCount = 12;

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
    final places = ref.watch(placesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('New workout')),
      body: profile.when(
        data: (p) => p == null
            ? const Center(child: Text('Set up your profile first.'))
            : places.when(
                data: (all) => _FormulaEditor(profile: p, places: all),
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) =>
                    Center(child: Text('Could not load places: $e')),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load profile: $e')),
      ),
    );
  }
}

class _FormulaEditor extends ConsumerStatefulWidget {
  const _FormulaEditor({required this.profile, required this.places});

  final UserProfileTableData profile;
  final List<PlacesTableData> places;

  @override
  ConsumerState<_FormulaEditor> createState() => _FormulaEditorState();
}

class _FormulaEditorState extends ConsumerState<_FormulaEditor> {
  late String _time = _durations.contains(widget.profile.timePref)
      ? widget.profile.timePref
      : _fallbackDuration;
  late WorkoutType _type = typeForStyle(widget.profile.stylePref);
  late List<FormulaBlock> _blocks = _suggested();
  /// Picked muscle targets for the current type.
  var _targets = <MuscleTarget>{};
  late final Future<List<ExercisesTableData>> _pool = ref
      .read(databaseProvider)
      .exerciseDao
      .getAllExercises();
  PlacesTableData? get _place => currentOf(widget.places);

  /// This session's equipment: the place's, plus unsaved tweaks.
  late OwnedEquipment _equipment = _equipmentOf(_place);
  static OwnedEquipment _equipmentOf(PlacesTableData? place) =>
      OwnedEquipment.decode(place?.equipment ?? '');
  Map<String, int> get _available => _equipment.eligibilityCounts;
  /// "No equipment" under Where: this session only, no place is changed.
  var _noEquipment = false;
  // Bumped when a chip replaces the equipment, so the picker starts over.
  var _resets = 0;

  void _useGear({required bool none}) => setState(() {
    _noEquipment = none;
    _equipment = none ? _equipmentOf(null) : _equipmentOf(_place);
    _resets++;
  });
  late final FitnessLevel _level = levelFromProfile(widget.profile.level);

  @override
  void didUpdateWidget(_FormulaEditor old) {
    super.didUpdateWidget(old);
    if (old.profile.stylePref != widget.profile.stylePref) {
      _type = typeForStyle(widget.profile.stylePref);
      _targets = {};
      _blocks = _suggested();
    }
    final before = currentOf(old.places);
    if (before?.id != _place?.id || before?.equipment != _place?.equipment) {
      _noEquipment = false;
      _equipment = _equipmentOf(_place);
    }
  }

  Future<void> _pickPlace(int id) async {
    try {
      await ref.read(databaseProvider).placeDao.markUsed(id);
    } catch (e, st) {
      debugPrint('Could not switch place: $e\n$st');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not switch place.')),
      );
    }
  }

  List<FormulaBlock> _suggested() => List.of(
    defaultFormula(
      goal: widget.profile.goal,
      time: _time,
      type: _type,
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
    final pool = await _pool;
    // A target picked before the gear changed may have no moves now.
    final targets = _targets.intersection(
      availableTargets(pool, _available, _level, _type),
    );
    final snapshot = ref.read(statsProvider).value;
    final fill = fillFormula(
      pool: pool,
      formula: formula,
      availableEquipment: _available,
      level: _level,
      type: _type,
      targets: targets,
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
        placeId: _noEquipment ? null : _place?.id,
        type: _type,
        targets: targets,
      ),
    );
  }

  // Expansion tiles styled like a CyberPanel. Not a CyberPanel itself: its
  // IntrinsicHeight mis-measures an animating ExpansionTile (overflow), and a
  // Material (not a DecoratedBox) is what keeps the tile's ink visible.
  Widget _section(Widget tile) => Material(
    color: context.look.card,
    shape: Border(
      left: BorderSide(color: context.look.accent, width: 3),
      top: BorderSide(color: context.look.line),
      right: BorderSide(color: context.look.line),
      bottom: BorderSide(color: context.look.line),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: context.look.card),
        child: tile,
      ),
    ),
  );

  Widget _chip(
    String label, {
    required bool selected,
    required VoidCallback onSelected,
    bool fill = false,
  }) {
    final look = context.look;
    // Minimal inverts a chosen chip: accent fill, light text.
    final inverted = look.panelStyle == PanelStyle.ruled;
    return ChoiceChip(
    // A chip hugs its label, so filling a column means widening the label.
    label: SizedBox(
      width: fill ? double.infinity : null,
      child: Text(
        label,
        textAlign: fill ? TextAlign.center : null,
        overflow: TextOverflow.ellipsis,
      ),
    ),
    selected: selected,
    selectedColor: inverted ? look.accent : look.accent.withValues(alpha: 0.2),
    labelStyle: selected && inverted ? TextStyle(color: look.onAccent) : null,
    checkmarkColor: selected && inverted ? look.onAccent : null,
    side: BorderSide(color: selected ? look.accent : look.line),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(look.chipRadius),
    ),
    onSelected: (_) => onSelected(),
  );
  }

  Widget _typeChip(WorkoutType type) => _chip(
    type.label,
    fill: true,
    selected: _type == type,
    onSelected: () => setState(() {
      _type = type;
      _targets = {};
      _blocks = _suggested();
    }),
  );

  Widget _targetRow(ThemeData theme) => FutureBuilder(
    future: _pool,
    builder: (context, snapshot) {
      final pool = snapshot.data;
      if (pool == null) return const SizedBox.shrink();
      final offered = availableTargets(pool, _available, _level, _type);
      final picked = _targets.intersection(offered);
      Widget pick(
        String label,
        Set<MuscleTarget> next, {
        required bool selected,
      }) => _chip(
        label,
        selected: selected,
        onSelected: () => setState(() => _targets = next),
      );
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Target', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                pick('All', {}, selected: picked.isEmpty),
                if (_type == WorkoutType.upperBody)
                  for (final p in upperPresets.entries)
                    if (p.value.intersection(offered) case final set
                        when set.isNotEmpty)
                      pick(
                        p.key,
                        p.value,
                        selected:
                            picked.length == set.length &&
                            picked.containsAll(set),
                      ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in targetsFor(_type).where(offered.contains))
                  pick(
                    t.label,
                    picked.contains(t)
                        ? picked.difference({t})
                        : {...picked, t},
                    selected: picked.contains(t),
                  ),
              ],
            ),
          ],
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = _blocks.fold<int>(0, (sum, b) => sum + b.count);
    final list = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CyberPanel(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Where?', style: theme.textTheme.titleLarge),
                    TextButton(
                      onPressed: () => context.push('/places'),
                      child: const Text('Manage places'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final place in widget.places)
                    _chip(
                      place.name,
                      selected: !_noEquipment && place.id == _place?.id,
                      onSelected: () {
                        _useGear(none: false);
                        _pickPlace(place.id);
                      },
                    ),
                  _chip(
                    'No equipment',
                    selected:
                        _noEquipment || (_place == null && _available.isEmpty),
                    onSelected: () => _useGear(none: true),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        CyberPanel(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('What?', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              // Two even columns: eight types as a ragged wrap read as clutter.
              // Rows, not LayoutBuilder: CyberPanel measures intrinsic height.
              for (var i = 0; i < WorkoutType.values.length; i += 2) ...[
                if (i > 0) const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _typeChip(WorkoutType.values[i])),
                    const SizedBox(width: 8),
                    Expanded(
                      child: i + 1 < WorkoutType.values.length
                          ? _typeChip(WorkoutType.values[i + 1])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ],
              if (targetsFor(_type).isNotEmpty) _targetRow(theme),
            ],
          ),
        ),
        const SizedBox(height: 8),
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
                    _chip(
                      d,
                      selected: _time == d,
                      onSelected: () => setState(() {
                        _time = d;
                        _blocks = _suggested();
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Level: ${_level.name}',
                  style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: context.look.labelFont,
                      color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _section(ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('Customize'),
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
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          children: [
            EquipmentPicker(
              // The picker reads `initial` once: a new place or an edit of
              // it needs a new picker. Session tweaks do not change the key.
              key: ValueKey('${_place?.id}:${_place?.equipment}:$_resets'),
              initial: _equipment,
              onChanged: (next) => setState(() {
                _equipment = next;
                if (next.eligibilityCounts.isNotEmpty) _noEquipment = false;
              }),
            ),
          ],
        )),
      ],
    );
    // Pinned so it stays on screen however long the options get.
    return Column(
      children: [
        Expanded(child: list),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: total > 0 ? _generate : null,
                child: const Text('Generate'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
