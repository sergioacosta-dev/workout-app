import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/timer_provider.dart';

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

class _DrillTimerTab extends ConsumerWidget {
  const _DrillTimerTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(drillTimerProvider);
    final notifier = ref.read(drillTimerProvider.notifier);
    final theme = Theme.of(context);

    final phaseColor = switch (state.phase) {
      TimerPhase.work => theme.colorScheme.primary,
      TimerPhase.rest => theme.colorScheme.tertiary,
      TimerPhase.done => theme.colorScheme.onSurfaceVariant,
      _ => theme.colorScheme.primary,
    };

    final phaseLabel = switch (state.phase) {
      TimerPhase.work => 'WORK',
      TimerPhase.rest => 'REST',
      TimerPhase.done => 'DONE',
      _ => 'READY',
    };

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (state.phase == TimerPhase.idle) ...[
            _SecondPicker('Work', state.workSec, notifier.setWorkSec),
            const SizedBox(height: 12),
            _SecondPicker('Rest', state.restSec, notifier.setRestSec),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Rounds: '),
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () =>
                      notifier.setRounds((state.rounds - 1).clamp(1, 99)),
                ),
                Text('${state.rounds}', style: theme.textTheme.titleLarge),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => notifier.setRounds(state.rounds + 1),
                ),
              ],
            ),
          ] else ...[
            Text(
              phaseLabel,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: phaseColor,
              ),
            ),
            Text(
              'Round ${state.currentRound} of ${state.rounds}',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Text(
              '${state.remaining}',
              style: TextStyle(
                fontSize: 96,
                fontWeight: FontWeight.w100,
                color: phaseColor,
              ),
            ),
          ],
          const Spacer(),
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

class _SecondPicker extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  const _SecondPicker(this.label, this.value, this.onChanged);

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      SizedBox(width: 64, child: Text('$label:', textAlign: TextAlign.right)),
      const SizedBox(width: 8),
      IconButton(
        icon: const Icon(Icons.remove),
        onPressed: () => onChanged((value - 5).clamp(5, 300)),
      ),
      Text('${value}s', style: Theme.of(context).textTheme.titleLarge),
      IconButton(
        icon: const Icon(Icons.add),
        onPressed: () => onChanged(value + 5),
      ),
    ],
  );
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

class _StretchTimerTabState extends ConsumerState<_StretchTimerTab> {
  final _nameCtrl = TextEditingController();
  int _holdSec = 30;

  void _addItem() {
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
  Widget build(BuildContext context) {
    final items = ref.watch(_stretchItemsProvider);
    final idx = ref.watch(_stretchIndexProvider);
    final secs = ref.watch(_stretchSecondsProvider);
    final running = ref.watch(_stretchRunningProvider);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (running && idx >= 0 && idx < items.length) ...[
            Text(
              items[idx].name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              '$secs s',
              style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w100),
            ),
            Text('${idx + 1} / ${items.length}'),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () =>
                  ref.read(_stretchRunningProvider.notifier).set(false),
              child: const Text('Stop'),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Stretch name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  children: [
                    const Text('Hold'),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () => setState(
                            () => _holdSec = (_holdSec - 5).clamp(5, 300),
                          ),
                        ),
                        Text('${_holdSec}s'),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => setState(() => _holdSec += 5),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle),
                  onPressed: _addItem,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: items.isEmpty
                  ? const Center(
                      child: Text('Add stretches to build a sequence.'),
                    )
                  : ReorderableListView(
                      onReorderItem: (a, b) {
                        final list = [...items];
                        final item = list.removeAt(a);
                        list.insert(b, item);
                        ref.read(_stretchItemsProvider.notifier).set(list);
                      },
                      children: items
                          .asMap()
                          .entries
                          .map(
                            (e) => ListTile(
                              key: ValueKey(e.key),
                              title: Text(e.value.name),
                              subtitle: Text('${e.value.holdSec}s hold'),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () {
                                  final list = [...items]..removeAt(e.key);
                                  ref
                                      .read(_stretchItemsProvider.notifier)
                                      .set(list);
                                },
                              ),
                            ),
                          )
                          .toList(),
                    ),
            ),
            if (items.isNotEmpty)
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
