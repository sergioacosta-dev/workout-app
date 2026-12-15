import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/timer_provider.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';

class ToolsScreen extends ConsumerStatefulWidget {
  const ToolsScreen({super.key});
  @override
  ConsumerState<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends ConsumerState<ToolsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Tools'),
      bottom: TabBar(
        controller: _tabs,
        tabs: const [
          Tab(text: 'Drill Timer'),
          Tab(text: 'Stretch Timer'),
        ],
      ),
    ),
    body: TabBarView(
      controller: _tabs,
      children: const [_DrillTimerTab(), _StretchTimerTab()],
    ),
  );
}

/// Mono-face number inside a ring that drains as [fraction] goes 1 -> 0.
class _TimerRing extends StatelessWidget {
  final String text;
  final double fraction;
  final Color color;
  final double fontSize;
  const _TimerRing(this.text, this.fraction, this.color, this.fontSize);

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 220,
    child: Stack(
      alignment: Alignment.center,
      children: [
        SizedBox.expand(
          child: CircularProgressIndicator(
            value: fraction.clamp(0.0, 1.0),
            strokeWidth: 6,
            color: color,
            backgroundColor: context.look.line,
          ),
        ),
        Text(
          text,
          style: TextStyle(
            fontFamily: context.look.labelFont,
            fontSize: fontSize,
            color: color,
          ),
        ),
      ],
    ),
  );
}

/// Label, minus, mono value, plus, inside a CyberPanel row.
class _Stepper extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  const _Stepper(this.label, this.value, this.onMinus, this.onPlus);

  @override
  Widget build(BuildContext context) => CyberPanel(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: context.look.mute,
              letterSpacing: 1,
            ),
          ),
        ),
        IconButton(icon: const Icon(Icons.remove), onPressed: onMinus),
        SizedBox(
          width: 64,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: context.look.labelFont,
              fontSize: 22,
              color: context.look.accent,
            ),
          ),
        ),
        IconButton(icon: const Icon(Icons.add), onPressed: onPlus),
      ],
    ),
  );
}

class _DrillTimerTab extends ConsumerWidget {
  const _DrillTimerTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(drillTimerProvider);
    final notifier = ref.read(drillTimerProvider.notifier);
    final theme = Theme.of(context);

    final phaseColor = switch (state.phase) {
      TimerPhase.work => context.look.accent,
      TimerPhase.rest => context.look.secondary,
      TimerPhase.done => context.look.ok,
      _ => context.look.accent,
    };

    final phaseLabel = switch (state.phase) {
      TimerPhase.work => 'WORK',
      TimerPhase.rest => 'REST',
      TimerPhase.done => 'DONE',
      _ => 'READY',
    };
    final phaseTotal = state.phase == TimerPhase.rest
        ? state.restSec
        : state.workSec;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: state.phase == TimerPhase.idle
                  ? Column(
                      children: [
                        _Stepper(
                          'Work',
                          '${state.workSec}s',
                          () => notifier.setWorkSec(
                            (state.workSec - 5).clamp(5, 300),
                          ),
                          () => notifier.setWorkSec(state.workSec + 5),
                        ),
                        const SizedBox(height: 12),
                        _Stepper(
                          'Rest',
                          '${state.restSec}s',
                          () => notifier.setRestSec(
                            (state.restSec - 5).clamp(5, 300),
                          ),
                          () => notifier.setRestSec(state.restSec + 5),
                        ),
                        const SizedBox(height: 12),
                        _Stepper(
                          'Rounds',
                          '${state.rounds}',
                          () => notifier.setRounds(
                            (state.rounds - 1).clamp(1, 99),
                          ),
                          () => notifier.setRounds(state.rounds + 1),
                        ),
                      ],
                    )
                  : Center(
                      child: Column(
                        children: [
                          Text(
                            phaseLabel,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: phaseColor,
                              letterSpacing: 2,
                            ),
                          ),
                          Text(
                            'Round ${state.currentRound} of ${state.rounds}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: context.look.mute,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _TimerRing(
                            // remaining stays at 1 after the last tick.
                            state.phase == TimerPhase.done
                                ? '0'
                                : '${state.remaining}',
                            state.phase == TimerPhase.done || phaseTotal == 0
                                ? 0
                                : state.remaining / phaseTotal,
                            phaseColor,
                            72,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          if (state.phase == TimerPhase.idle)
            FilledButton.icon(
              onPressed: notifier.start,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start'),
            )
          else if (state.phase == TimerPhase.done)
            FilledButton(onPressed: notifier.reset, child: const Text('Reset'))
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: notifier.reset,
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: state.isRunning
                        ? notifier.pause
                        : notifier.resume,
                    child: Text(state.isRunning ? 'Pause' : 'Resume'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// --- Stretch Timer ---

class _StretchItem {
  final String name;
  final int holdSec;
  _StretchItem(this.name, this.holdSec);
}

class _SimpleNotifier<T> extends Notifier<T> {
  final T _initial;
  _SimpleNotifier(this._initial);
  @override
  T build() => _initial;
  void set(T value) => state = value;
}

final _stretchItemsProvider =
    NotifierProvider<_SimpleNotifier<List<_StretchItem>>, List<_StretchItem>>(
      () => _SimpleNotifier([]),
    );
final _stretchIndexProvider = NotifierProvider<_SimpleNotifier<int>, int>(
  () => _SimpleNotifier(-1),
);
final _stretchSecondsProvider = NotifierProvider<_SimpleNotifier<int>, int>(
  () => _SimpleNotifier(0),
);
final _stretchRunningProvider = NotifierProvider<_SimpleNotifier<bool>, bool>(
  () => _SimpleNotifier(false),
);

class _StretchTimerTab extends ConsumerStatefulWidget {
  const _StretchTimerTab();
  @override
  ConsumerState<_StretchTimerTab> createState() => _StretchTimerTabState();
}

class _StretchTimerTabState extends ConsumerState<_StretchTimerTab>
    with WidgetsBindingObserver {
  final _nameCtrl = TextEditingController();
  final _nameFocus = FocusNode();
  int _holdSec = 30;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  // Rebuild when the keyboard opens or closes so Start tracks the real inset.
  @override
  void didChangeMetrics() => setState(() {});

  void _addItem() {
    _nameFocus.unfocus();
    if (_nameCtrl.text.trim().isEmpty) return;
    ref.read(_stretchItemsProvider.notifier).set([
      ...ref.read(_stretchItemsProvider),
      _StretchItem(_nameCtrl.text.trim(), _holdSec),
    ]);
    _nameCtrl.clear();
  }

  Future<void> _start() async {
    final items = ref.read(_stretchItemsProvider);
    if (items.isEmpty) return;
    ref.read(_stretchIndexProvider.notifier).set(0);
    ref.read(_stretchSecondsProvider.notifier).set(items[0].holdSec);
    ref.read(_stretchRunningProvider.notifier).set(true);
    await _runSequence();
  }

  Future<void> _runSequence() async {
    final items = ref.read(_stretchItemsProvider);
    while (true) {
      final idx = ref.read(_stretchIndexProvider);
      if (idx >= items.length) {
        ref.read(_stretchRunningProvider.notifier).set(false);
        ref.read(_stretchIndexProvider.notifier).set(-1);
        break;
      }
      var secs = items[idx].holdSec;
      ref.read(_stretchSecondsProvider.notifier).set(secs);
      while (secs > 0 && ref.read(_stretchRunningProvider)) {
        await Future.delayed(const Duration(seconds: 1));
        if (!ref.read(_stretchRunningProvider)) break;
        secs--;
        ref.read(_stretchSecondsProvider.notifier).set(secs);
      }
      if (!ref.read(_stretchRunningProvider)) break;
      ref.read(_stretchIndexProvider.notifier).set(idx + 1);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _nameCtrl.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(_stretchItemsProvider);
    final idx = ref.watch(_stretchIndexProvider);
    final secs = ref.watch(_stretchSecondsProvider);
    final running = ref.watch(_stretchRunningProvider);
    final theme = Theme.of(context);
    // Raw view inset: the shell Scaffold strips it from MediaQuery.
    final keyboardOpen = View.of(context).viewInsets.bottom > 0;

    if (running && idx >= 0 && idx < items.length) {
      final total = items[idx].holdSec;
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        items[idx].name,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${idx + 1} / ${items.length}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: context.look.mute,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _TimerRing(
                        '$secs s',
                        total == 0 ? 0 : secs / total,
                        context.look.accent,
                        56,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () =>
                  ref.read(_stretchRunningProvider.notifier).set(false),
              child: const Text('Stop'),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Scrolls on its own when the keyboard leaves too little height.
          Flexible(
            flex: 0,
            child: SingleChildScrollView(
              child: CyberPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _nameCtrl,
                      focusNode: _nameFocus,
                      onTapOutside: (_) => _nameFocus.unfocus(),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addItem(),
                      decoration: const InputDecoration(
                        labelText: 'Stretch name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          'HOLD',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: context.look.mute,
                            letterSpacing: 1,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () => setState(
                            () => _holdSec = (_holdSec - 5).clamp(5, 300),
                          ),
                        ),
                        Text(
                          '${_holdSec}s',
                          style: TextStyle(
                            fontFamily: context.look.labelFont,
                            fontSize: 18,
                            color: context.look.accent,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => setState(() => _holdSec += 5),
                        ),
                        const Spacer(),
                        IconButton(
                          iconSize: 36,
                          color: context.look.accent,
                          tooltip: 'Add stretch',
                          icon: const Icon(Icons.add_circle),
                          onPressed: _addItem,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      'Add stretches to build a sequence.',
                      style: TextStyle(color: context.look.mute),
                    ),
                  )
                : ReorderableListView(
                    onReorderItem: (a, b) {
                      final list = [...items];
                      final item = list.removeAt(a);
                      list.insert(b, item);
                      ref.read(_stretchItemsProvider.notifier).set(list);
                    },
                    children: [
                      for (final e in items.asMap().entries)
                        Padding(
                          key: ValueKey(e.key),
                          padding: const EdgeInsets.only(bottom: 8),
                          child: CyberPanel(
                            padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        e.value.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      Text(
                                        '${e.value.holdSec}s hold',
                                        style: TextStyle(
                                          fontFamily: context.look.labelFont,
                                          color: context.look.mute,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () {
                                    final list = [...items]..removeAt(e.key);
                                    ref
                                        .read(_stretchItemsProvider.notifier)
                                        .set(list);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          if (items.isNotEmpty && !keyboardOpen) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _start,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start Sequence'),
            ),
          ],
        ],
      ),
    );
  }
}
