import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/coaching/coaching_library.dart';
import '../../data/daos/session_dao.dart';
import '../../data/database.dart';
import '../../domain/dumbbell_suggestion.dart';
import '../../domain/equipment_needs.dart';
import '../../domain/owned_equipment.dart';
import '../../domain/rep_range.dart';
import '../../domain/weight_units.dart';
import '../../providers/activity_providers.dart';
import '../../providers/assessment_providers.dart';
import '../../providers/database_provider.dart';
import '../../providers/stats_provider.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';
import '../../widgets/dumbbell_prompt.dart';
import '../../widgets/rep_stepper.dart';
import '../../widgets/rest_view.dart';
import '../../widgets/set_timer.dart';
import '../../widgets/segment_bar.dart';
import '../../widgets/set_dots.dart';

const _kDefaultReps = 8;
const _kMaxReps = 99;

class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  final int routineId;
  const ActiveWorkoutScreen({super.key, required this.routineId});
  @override
  ConsumerState<ActiveWorkoutScreen> createState() =>
      _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen> {
  List<RoutineExercisesTableData> _routineExercises = [];
  List<ExercisesTableData> _exercises = [];
  final Map<int, LastPerformance?> _lastTime = {};
  final Map<int, DumbbellSuggestion?> _suggestions = {};
  // Exercises whose last session reached target + 2: the weight steps up, so
  // the stepper restarts at the target (tapping through must not climb again).
  final Set<int> _reachedTopLast = {};
  OwnedEquipment _owned = const OwnedEquipment();
  RoutinesTableData? _routine;
  int _sessionId = -1;
  int _exerciseIndex = 0;
  int _currentSet = 1;
  int _reps = _kDefaultReps;
  final _weightCtrl = TextEditingController();
  bool _loading = true;
  bool _resting = false;
  bool _saving = false; // blocks double taps while a set is being written
  int _restSec = 0; // rest after the set just logged
  bool _showInfo = false;
  String? _error;
  int _elapsedSec = 0;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSec++);
    });
    _init();
  }

  @override
  void dispose() {
    _clock?.cancel();
    _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    try {
      final db = ref.read(databaseProvider);
      _routine = await db.routineDao.getRoutineById(widget.routineId);
      _routineExercises = await db.routineDao.getRoutineExercises(
        widget.routineId,
      );
      final all = await db.exerciseDao.getAllExercises();
      _exercises = _routineExercises
          .map((re) => all.firstWhere((e) => e.id == re.exerciseId))
          .toList();
      _sessionId = await db.sessionDao.startSession(widget.routineId);
      for (final ex in _exercises) {
        _lastTime[ex.id] ??= await db.sessionDao
            .lastPerformance(ex.id, excludeSessionId: _sessionId);
      }
      await _loadDumbbellSuggestions(db);
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (_exercises.isNotEmpty) {
          _resetRepsForExercise();
          _prefillWeight();
        }
      });
    } catch (e, st) {
      debugPrint('ActiveWorkoutScreen._init failed: $e\n$st');
      if (mounted) {
        setState(() {
          _error = 'Could not load this workout.';
          _loading = false;
        });
      }
    }
  }

  /// Owned dumbbells come from the workout's place (or the current one if it
  /// has none); a missing or unreadable place just means no suggestions
  /// ("Choose a weight").
  Future<void> _loadDumbbellSuggestions(AppDatabase db) async {
    try {
      final place = await db.placeDao.placeFor(_routine?.placeId);
      if (place != null) _owned = OwnedEquipment.decode(place.equipment);
    } catch (e, st) {
      debugPrint('ActiveWorkoutScreen: place unavailable: $e\n$st');
    }
    for (final ex in _exercises) {
      if (!_usesDumbbells(ex) || _suggestions.containsKey(ex.id)) continue;
      final last = await db.sessionDao
          .lastExerciseSets(ex.id, excludeSessionId: _sessionId);
      final sets = last?.sets ?? const [];
      final top = reachedTop([for (final s in sets) s.reps], last?.targetReps);
      if (top) _reachedTopLast.add(ex.id);
      _suggestions[ex.id] = suggestDumbbell(
        ownedKg: _owned.dumbbellsKg,
        requiredQty: ex.requiredQty,
        lastWeightKg: sets.isEmpty ? null : sets.last.weightKg,
        lastReachedTop: top,
      );
    }
  }

  static bool _usesDumbbells(ExercisesTableData e) =>
      primaryEquipment(e.equipment) == 'dumbbells';

  static bool _takesWeight(ExercisesTableData e) =>
      takesWeight(equipment: e.equipment, isHold: e.isHold, name: e.name);

  WeightUnit get _unit => _owned.unit;

  static String _plainNumber(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  /// Weight field starts at the suggestion (in the user's unit), else empty.
  void _prefillWeight() {
    final s = _suggestions[_currentExercise.id];
    _weightCtrl.text =
        s == null ? '' : _plainNumber((fromKg(s.weightKg, _unit) * 2).round() / 2);
  }

  RoutineExercisesTableData get _currentRE => _routineExercises[_exerciseIndex];
  ExercisesTableData get _currentExercise => _exercises[_exerciseIndex];
  /// Done for a duration, not counted: holds, plus any row planned in seconds.
  bool get _isTimed =>
      _currentExercise.isHold ||
      (_currentRE.reps == null && _currentRE.durationSec != null);
  bool get _isFinalSet =>
      _currentSet >= _currentRE.sets &&
      _exerciseIndex >= _routineExercises.length - 1;

  /// Entering an exercise: last-time reps, else the routine's reps, else 8.
  /// Between sets [_reps] is kept, so it carries the previous set's reps.
  void _resetRepsForExercise() {
    final stepsUp = _reachedTopLast.contains(_currentExercise.id);
    final seed =
        (stepsUp ? null : _lastTime[_currentExercise.id]?.reps) ?? _currentRE.reps;
    _reps = (seed ?? _kDefaultReps).clamp(1, _kMaxReps);
  }

  Future<void> _logAndAdvance() async {
    // _saving: a write is in flight. _resting: a stale tap from the frame
    // before the rest view replaced this button.
    if (_saving || _resting) return;
    final takesWeight = _takesWeight(_currentExercise);
    final typed =
        takesWeight ? double.tryParse(_weightCtrl.text.trim()) : null;
    if (!_isTimed && _reps <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reps must be greater than 0')),
      );
      return;
    }
    if (typed != null &&
        (typed < 0 || !typed.isFinite || toKg(typed, _unit) > kMaxWeightKg)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(typed.isFinite && typed < 0
              ? 'Weight cannot be negative'
              : 'Enter a valid weight'),
        ),
      );
      return;
    }

    final weight = typed == null ? null : toKg(typed, _unit);
    setState(() => _saving = true);
    var leaving = false;
    try {
      final db = ref.read(databaseProvider);
      final timed = _isTimed;
      await db.sessionDao.logSet(
        sessionId: _sessionId,
        exerciseId: _currentExercise.id,
        setNumber: _currentSet,
        reps: timed ? null : _reps,
        weightKg: weight,
        holdSec: timed ? _currentRE.durationSec : null,
      );

      if (_isFinalSet) {
        await db.sessionDao.completeSession(_sessionId);
        ref.invalidate(weekActivityProvider);
        ref.invalidate(statsProvider);
        ref.invalidate(lastWorkoutProvider);
        leaving = true; // stay disabled while the route changes
        if (mounted) {
          final level = _routine?.style == 'assessment'
              ? assessmentLevelOfRoutineName(_routine!.name)
              : null;
          context.go(level == null
              ? '/summary/$_sessionId'
              : '/assessment/rate/$_sessionId?level=$level');
        }
        return;
      }
      if (mounted) _advance(_currentSet >= _currentRE.sets);
    } catch (e, st) {
      debugPrint('ActiveWorkoutScreen._logAndAdvance failed: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save that set. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted && !leaving) setState(() => _saving = false);
    }
  }

  /// Rests after every non-final set, using the finished row's restSec;
  /// the rest view previews the next set (possibly of the next exercise).
  void _advance(bool isLastSet) {
    setState(() {
      _restSec = _currentRE.restSec;
      if (isLastSet) {
        _exerciseIndex++;
        _currentSet = 1;
        _showInfo = false;
        _weightCtrl.clear();
        if (_exerciseIndex < _exercises.length) {
          _resetRepsForExercise();
          _prefillWeight();
        }
      } else {
        _currentSet++;
      }
      _resting = _restSec > 0;
    });
  }

  Future<void> _confirmQuit() async {
    final end = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quit workout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep going'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('End workout'),
          ),
        ],
      ),
    );
    if (end != true) return;
    if (_sessionId != -1) {
      try {
        await ref.read(databaseProvider).sessionDao.finishEarly(_sessionId);
        ref.invalidate(weekActivityProvider);
        ref.invalidate(statsProvider);
        ref.invalidate(lastWorkoutProvider);
      } catch (e, st) {
        // Sets already logged stay saved; only the session's end state is lost.
        debugPrint('ActiveWorkoutScreen.finishEarly failed: $e\n$st');
      }
    }
    if (mounted) context.go('/');
  }

  String get _elapsed {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(_elapsedSec ~/ 60)}:${two(_elapsedSec % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return _noWorkout(const CircularProgressIndicator());
    }
    if (_error != null) {
      return _noWorkout(Text(_error!));
    }
    if (_routineExercises.isEmpty) {
      return _noWorkout(const Text('No exercises in this routine.'));
    }

    final text = Theme.of(context).textTheme;
    final scaffold = Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Quit workout',
          icon: const Icon(Icons.close),
          onPressed: _confirmQuit,
        ),
        title: Text(
          _routine?.name ?? 'Workout',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Semantics(
                label: 'Elapsed $_elapsed',
                child: Text(_elapsed,
                    style: text.titleMedium
                        ?.copyWith(fontFamily: context.look.labelFont)),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
              child: SegmentBar(
                total: _routineExercises.length,
                current: _exerciseIndex,
              ),
            ),
            Expanded(
              child: _resting
                  ? Center(
                      child: SingleChildScrollView(
                        child: RestView(
                          key: ValueKey('rest-$_exerciseIndex-$_currentSet'),
                          totalSec: _restSec,
                          nextTitle:
                              '${_currentExercise.name} · set $_currentSet',
                          nextHint: _isTimed
                              ? null
                              : 'Aim for $_reps+ reps',
                          onDone: () {
                            if (mounted) setState(() => _resting = false);
                          },
                        ),
                      ),
                    )
                  : _buildExerciseView(),
            ),
          ],
        ),
      ),
    );
    // System back asks like the close button, so sets are never orphaned.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmQuit();
      },
      child: scaffold,
    );
  }

  /// Loading, error and empty states. Review opens this screen with `go`, so
  /// there may be nothing to pop back to.
  Widget _noWorkout(Widget body) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        tooltip: 'Close',
        icon: const Icon(Icons.close),
        onPressed: () => context.go('/'),
      ),
    ),
    body: Center(child: body),
  );

  Widget _buildExerciseView() {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final muted = theme.colorScheme.onSurfaceVariant;
    final ex = _currentExercise;
    final re = _currentRE;
    final last = _lastTime[ex.id];

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(ex.name, style: text.headlineMedium)),
                    IconButton(
                      tooltip: 'Instructions',
                      isSelected: _showInfo,
                      icon: const Icon(Icons.info_outline),
                      selectedIcon: const Icon(Icons.info),
                      onPressed: () => setState(() => _showInfo = !_showInfo),
                    ),
                  ],
                ),
                Text(
                  ex.muscleGroups.split(',').map((m) => m.trim()).join(' · '),
                  style: text.bodyMedium?.copyWith(color: muted),
                ),
                const SizedBox(height: 12),
                SetDots(total: re.sets, current: _currentSet),
                if (_showInfo) ...[
                  const SizedBox(height: 12),
                  Text(ex.instructions, style: text.bodyMedium),
                ],
                if (last != null) ...[
                  const SizedBox(height: 16),
                  _LastTimeCard(last: last, isHold: ex.isHold, unit: _unit),
                ],
                const SizedBox(height: 24),
                if (_isTimed)
                  Center(
                    child: Text(
                      re.durationSec == null
                          ? 'Hold'
                          : '${ex.isHold ? 'Hold' : 'Go'} for '
                              '${formatDuration(re.durationSec!)}',
                      style: text.headlineLarge,
                    ),
                  ),
                if (_isTimed && re.durationSec != null) ...[
                  const SizedBox(height: 16),
                  SetTimer(
                    key: ValueKey('timer-$_exerciseIndex-$_currentSet'),
                    seconds: re.durationSec!,
                  ),
                ],
                if (!_isTimed)
                  Center(
                    child: RepStepper(
                      value: _reps,
                      max: _kMaxReps,
                      onChanged: (v) => setState(() => _reps = v),
                    ),
                  ),
                if (!_isTimed && kCoaching[ex.name]?.repLine != null) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      kCoaching[ex.name]!.repLine!,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(color: muted),
                    ),
                  ),
                ],
                if (!_isTimed && re.reps != null) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Target ${formatRepRange(re.reps!)} reps',
                      style: text.bodyMedium?.copyWith(
                        fontFamily: context.look.labelFont,
                        color: muted,
                      ),
                    ),
                  ),
                ],
                if (_usesDumbbells(ex)) ...[
                  const SizedBox(height: 16),
                  DumbbellPrompt(
                    text: _suggestions[ex.id] == null
                        ? 'Choose a weight'
                        : dumbbellInstruction(_suggestions[ex.id]!, _unit),
                  ),
                ],
                if (_takesWeight(ex)) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: _weightCtrl,
                    // The iOS number pad has no Done key.
                    onTapOutside: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    decoration: InputDecoration(
                      labelText: 'Weight (${_unit.name}, optional)',
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : _logAndAdvance,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                textStyle: text.titleMedium,
              ),
              child: Text(_isFinalSet ? 'Finish workout' : 'Done set $_currentSet'),
            ),
          ),
        ),
      ],
    );
  }
}

class _LastTimeCard extends StatelessWidget {
  const _LastTimeCard({
    required this.last,
    required this.isHold,
    required this.unit,
  });

  final LastPerformance last;
  final bool isHold;
  final WeightUnit unit;

  String get _summary {
    final base = last.holdSec != null && (isHold || last.reps == null)
        ? '${formatDuration(last.holdSec!)}${isHold ? ' hold' : ''}'
        : last.reps != null
            ? '${last.sets} x ${last.reps} reps'
            : '${last.sets} sets';
    final w = last.weightKg;
    return w == null ? base : '$base · ${formatWeight(w, unit)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      child: CyberPanel(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last time',
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: context.look.mute),
            ),
            const SizedBox(height: 4),
            Text(
              _summary,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontFamily: context.look.labelFont),
            ),
          ],
        ),
      ),
    );
  }
}
