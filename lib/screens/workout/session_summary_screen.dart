import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/database_provider.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';

/// What the screen shows; null from [_load] means the session doesn't exist.
typedef _Summary = ({int minutes, int sets, int reps, int monthCount});

class SessionSummaryScreen extends ConsumerStatefulWidget {
  final int sessionId;
  const SessionSummaryScreen({super.key, required this.sessionId});

  @override
  ConsumerState<SessionSummaryScreen> createState() =>
      _SessionSummaryScreenState();
}

class _SessionSummaryScreenState extends ConsumerState<SessionSummaryScreen> {
  // Held in state so rebuilds don't requery.
  late final Future<_Summary?> _future = _load();

  Future<_Summary?> _load() async {
    try {
      return await _query();
    } catch (e, st) {
      debugPrint('SessionSummaryScreen._load failed: $e\n$st');
      return null; // shown as "not found"
    }
  }

  Future<_Summary?> _query() async {
    final dao = ref.read(databaseProvider).sessionDao;
    final session = await dao.getSession(widget.sessionId);
    if (session == null) return null;
    final sets = await dao.getSetsForSession(widget.sessionId);
    final now = DateTime.now();
    final done = session.completedAt;
    return (
      minutes: done == null ? 0 : done.difference(session.startedAt).inMinutes,
      sets: sets.length,
      reps: sets.fold<int>(0, (sum, s) => sum + (s.reps ?? 0)),
      monthCount: await dao.completedCountSince(
        DateTime(now.year, now.month, 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Back goes Home, like Done; the finished workout has nowhere to go back to.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/');
      },
      child: Scaffold(
        body: SafeArea(
          child: FutureBuilder<_Summary?>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final summary = snap.data; // null on error too
              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: summary == null
                          ? const _NotFound()
                          : _Body(summary: summary),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        textStyle: Theme.of(context).textTheme.titleMedium,
                      ),
                      onPressed: () => context.go('/'),
                      child: const Text('Done'),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 48),
    child: Center(
      child: Text(
        'Workout not found',
        style: Theme.of(context).textTheme.titleMedium,
      ),
    ),
  );
}

class _Body extends StatelessWidget {
  final _Summary summary;
  const _Body({required this.summary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final n = summary.monthCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(Icons.check_circle, size: 72, color: theme.colorScheme.tertiary),
        const SizedBox(height: 12),
        Text(
          'Nice work',
          textAlign: TextAlign.center,
          style: theme.textTheme.displaySmall,
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _Stat(
                const Key('stat-minutes'),
                '${summary.minutes}',
                'min',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Stat(const Key('stat-sets'), '${summary.sets}', 'sets'),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Stat(const Key('stat-reps'), '${summary.reps}', 'reps'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CyberPanel(
          onTap: () => context.go('/history'),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Text('This month', style: theme.textTheme.titleMedium),
              ),
              Text(
                '$n ${n == 1 ? 'workout' : 'workouts'}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFamily: context.look.labelFont,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat(Key key, this.value, this.label) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CyberPanel(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontFamily: context.look.labelFont,
              ),
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: context.look.mute,
            ),
          ),
        ],
      ),
    );
  }
}
