import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/database_provider.dart';
import '../../data/database.dart';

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
  RoutinesTableData? _routine;
  int _sessionId = -1;
  int _exerciseIndex = 0;
  int _currentSet = 1;
  int? _repsInput;
  double? _weightInput;
  bool _loading = true;
  bool _resting = false;
  int _restCountdown = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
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
      if (mounted) setState(() => _loading = false);
    } catch (e, st) {
      debugPrint('ActiveWorkoutScreen._init failed: $e\n$st');
      if (mounted)
        setState(() {
          _error = 'Could not load this workout.';
          _loading = false;
        });
    }
  }

  RoutineExercisesTableData get _currentRE => _routineExercises[_exerciseIndex];
  ExercisesTableData get _currentExercise => _exercises[_exerciseIndex];

  Future<void> _logAndAdvance() async {
    if (!_currentExercise.isHold) {
      if (_repsInput != null && _repsInput! <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reps must be greater than 0')),
        );
        return;
      }
      if (_weightInput != null && _weightInput! < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Weight cannot be negative')),
        );
        return;
      }
    }

    try {
      final db = ref.read(databaseProvider);
      await db.sessionDao.logSet(
        sessionId: _sessionId,
        exerciseId: _currentExercise.id,
        setNumber: _currentSet,
        reps: _repsInput,
        weightKg: _weightInput,
        holdSec: _currentExercise.isHold ? _currentRE.durationSec : null,
      );

      final isLastSet = _currentSet >= _currentRE.sets;
      final isLastExercise = _exerciseIndex >= _routineExercises.length - 1;

      if (isLastSet && isLastExercise) {
        await db.sessionDao.completeSession(_sessionId);
        if (mounted) context.go('/summary/$_sessionId');
        return;
      }
      _advance(isLastSet);
    } catch (e, st) {
      debugPrint('ActiveWorkoutScreen._logAndAdvance failed: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save that set. Please try again.'),
          ),
        );
      }
    }
  }

  void _advance(bool isLastSet) {
    if (isLastSet) {
      setState(() {
        _exerciseIndex++;
        _currentSet = 1;
        _repsInput = null;
        _weightInput = null;
      });
    } else {
      setState(() {
        _currentSet++;
        _repsInput = null;
        _weightInput = null;
        _resting = true;
        _restCountdown = _currentRE.restSec;
      });
      _runRest();
    }
  }

  Future<void> _runRest() async {
    while (_restCountdown > 0 && _resting) {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) setState(() => _restCountdown--);
    }
    if (mounted) setState(() => _resting = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(_error!)),
      );
    }
    if (_routineExercises.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('No exercises in this routine.')),
      );
    }

    final ex = _currentExercise;
    final re = _currentRE;

    return Scaffold(
      appBar: AppBar(
        title: Text(_routine?.name ?? 'Workout'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Quit workout?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Keep going'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    context.go('/');
                  },
                  child: const Text('Quit'),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _resting ? _buildRestView() : _buildExerciseView(ex, re),
      ),
    );
  }

  Widget _buildRestView() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Text(
        'Rest',
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 16),
      Text(
        '$_restCountdown s',
        style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w200),
      ),
      const SizedBox(height: 32),
      FilledButton(
        onPressed: () => setState(() => _resting = false),
        child: const Text('Skip Rest'),
      ),
    ],
  );

  Widget _buildExerciseView(
    ExercisesTableData ex,
    RoutineExercisesTableData re,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Exercise ${_exerciseIndex + 1} of ${_routineExercises.length}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 4),
      Text(
        ex.name,
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 4),
      Text(
        'Set $_currentSet of ${re.sets}',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 16),
      Text(ex.instructions, style: Theme.of(context).textTheme.bodyMedium),
      const Spacer(),
      if (!ex.isHold) ...[
        TextFormField(
          decoration: const InputDecoration(
            labelText: 'Reps',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          onChanged: (v) => _repsInput = int.tryParse(v),
        ),
        const SizedBox(height: 12),
        TextFormField(
          decoration: const InputDecoration(
            labelText: 'Weight (kg) — optional',
            border: OutlineInputBorder(),
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (v) => _weightInput = double.tryParse(v),
        ),
      ] else
        Text(
          'Hold for ${re.durationSec}s',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
      const SizedBox(height: 24),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: _logAndAdvance,
          child: Text(
            _exerciseIndex >= _routineExercises.length - 1 &&
                    _currentSet >= re.sets
                ? 'Finish Workout'
                : 'Done — Next',
          ),
        ),
      ),
    ],
  );
}
