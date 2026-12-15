import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/practice_plan.dart';
import '../../services/practice_cues.dart';
import '../../theme/app_look.dart';

/// The pace guide / timer. Owns the only clock.
class PracticeRunView extends ConsumerStatefulWidget {
  const PracticeRunView({
    super.key,
    required this.sides,
    required this.cues,
    required this.onFinished,
    this.timedWord = 'GO',
  });

  final List<List<PracticeStep>> sides;
  final List<String> cues;
  final VoidCallback onFinished;
  final String timedWord;

  @override
  ConsumerState<PracticeRunView> createState() => _PracticeRunViewState();
}

class _PracticeRunViewState extends ConsumerState<PracticeRunView>
    with WidgetsBindingObserver {
  late final PracticeCues _platform;
  late PracticeCursor _cursor;
  Timer? _clock;
  int _side = 0;
  bool _paused = false;
  bool _switching = false;
  bool _muted = false;

  List<PracticeStep> get _steps => widget.sides[_side];

  @override
  void initState() {
    super.initState();
    // Kept so dispose does not need ref.
    _platform = ref.read(practiceCuesProvider);
    _platform.keepAwake(true);
    WidgetsBinding.instance.addObserver(this);
    _cursor = PracticeCursor.start(_steps);
    _startClock();
  }

  @override
  void dispose() {
    _clock?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _platform.keepAwake(false);
    super.dispose();
  }

  /// Leaving the app pauses; coming back waits for Resume.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && !_paused && !_switching) _pause();
  }

  /// Cancels first, so two taps can never leave two clocks running.
  void _startClock() {
    _clock?.cancel();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  /// A paused phone may sleep; it is only held awake while the guide runs.
  void _pause() {
    _clock?.cancel();
    _platform.keepAwake(false);
    setState(() => _paused = true);
  }

  void _resume() {
    _platform.keepAwake(true);
    _startClock();
    setState(() => _paused = false);
  }

  void _beep() {
    if (!_muted) _platform.beep();
  }

  void _tick() {
    final next = _cursor.tick(_steps);
    if (next != null) {
      if (next.index != _cursor.index) _beep();
      setState(() => _cursor = next);
      return;
    }
    _clock?.cancel();
    _beep();
    if (_side + 1 < widget.sides.length) {
      setState(() => _switching = true);
    } else {
      widget.onFinished();
    }
  }

  void _startNextSide() {
    if (!_switching) return;
    setState(() {
      _switching = false;
      _paused = false;
      _side++;
      _cursor = PracticeCursor.start(_steps);
    });
    _startClock();
  }

  String get _word => switch (_steps[_cursor.index].phase) {
    PracticePhase.ready => 'GET READY',
    PracticePhase.lower => 'LOWER',
    PracticePhase.hold => 'HOLD',
    PracticePhase.lift => 'LIFT',
    PracticePhase.timed => widget.timedWord,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rep = _steps[_cursor.index].rep;
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            key: const ValueKey('mute'),
            tooltip: _muted ? 'Turn beeps on' : 'Turn beeps off',
            icon: Icon(_muted ? Icons.volume_off : Icons.volume_up),
            onPressed: () => setState(() => _muted = !_muted),
          ),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  if (widget.sides.length > 1)
                    Text('Side ${_side + 1} of ${widget.sides.length}'),
                  if (_switching)
                    Text('Switch sides', style: text.headlineLarge)
                  else ...[
                    Text(
                      _word,
                      textAlign: TextAlign.center,
                      style: text.headlineLarge?.copyWith(
                        color: context.look.accent,
                      ),
                    ),
                    Text(
                      '${_cursor.remaining}',
                      key: const ValueKey('countdown'),
                      style: text.displayLarge,
                    ),
                    if (rep > 0) Text('Rep $rep of $kPracticeReps'),
                  ],
                  const SizedBox(height: 24),
                  for (final cue in widget.cues)
                    Text(
                      cue,
                      textAlign: TextAlign.center,
                      style: text.titleMedium,
                    ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: _switching
                    ? FilledButton(
                        onPressed: _startNextSide,
                        child: const Text('Start'),
                      )
                    : FilledButton(
                        onPressed: _paused ? _resume : _pause,
                        child: Text(_paused ? 'Resume' : 'Pause'),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _clock?.cancel();
                    widget.onFinished();
                  },
                  child: const Text('End early'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
