import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/stat_mapping.dart';
import '../../providers/database_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/assessment_providers.dart';
import '../../providers/stats_provider.dart';
import '../../theme/app_look.dart';
import '../../widgets/body_map.dart';
import '../../widgets/cyber_panel.dart';
import '../../widgets/hazard_banner.dart';
import 'log_panel.dart';
import 'radar_panel.dart';
import 'telemetry_panel.dart';

String statLabel(StatKind k) => k.name.toUpperCase();

String _title(StatKind k) => k.name[0].toUpperCase() + k.name.substring(1);

/// What to train to raise a stat.
const _lean = {
  StatKind.push: 'push',
  StatKind.pull: 'pull',
  StatKind.legs: 'legs',
  StatKind.core: 'core',
  StatKind.stam: 'cardio',
  StatKind.flex: 'mobility',
};

/// "A", "A and B", "A, B and C".
String joinAnd(List<String> xs) => xs.length < 2
    ? xs.join()
    : '${xs.sublist(0, xs.length - 1).join(', ')} and ${xs.last}';

/// Names the weak stats, weakest first: "Pull and Flex".
String weakNames(List<StatKind> weak) => joinAnd(weak.map(_title).toList());

String imbalanceText(StatsSnapshot s) {
  final parts = [
    for (final k in s.weak) '${_title(k)} ${(s.stats[k] ?? 0).round()}',
  ];
  final verb = parts.length == 1 ? 'is' : 'are';
  final train = joinAnd(s.weak.map((k) => _lean[k]!).toList());
  return '${joinAnd(parts)} $verb lagging. Train $train to bring '
      '${parts.length == 1 ? 'it' : 'them'} up.';
}

enum StatsPanel { status, radar, telemetry, log }

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  StatsPanel _panel = StatsPanel.status;
  StatKind? _selected;

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(statsProvider);
    return Scaffold(
      body: SafeArea(
        child: snap.when(
          data: (s) => Column(
            children: [
              _PanelButtons(
                open: _panel,
                onOpen: (p) => setState(() => _panel = p),
              ),
              Expanded(
                child: _panel == StatsPanel.status
                    ? _StatsBody(s)
                    : _history(s),
              ),
            ],
          ),
          loading: () => const _Spinner(),
          error: (e, st) {
            debugPrint('StatsScreen: statsProvider failed: $e\n$st');
            return _LoadError(
              'Could not load stats.',
              () => ref.invalidate(statsProvider),
            );
          },
        ),
      ),
    );
  }

  Widget _history(StatsSnapshot s) => ref
      .watch(historyProvider)
      .when(
        data: (h) {
          if (!h.hasHistory && s.assessedLevel == null) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Finish a session to fill this panel.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final selected =
              _selected ?? (s.weak.isEmpty ? StatKind.push : s.weak.first);
          void select(StatKind k) => setState(() => _selected = k);
          return switch (_panel) {
            StatsPanel.radar => RadarPanel(
              snapshot: s,
              history: h,
              selected: selected,
              onSelect: select,
            ),
            StatsPanel.telemetry => TelemetryPanel(
              snapshot: s,
              history: h,
              selected: selected,
              onSelect: select,
            ),
            StatsPanel.log => LogPanel(history: h),
            StatsPanel.status => _StatsBody(s),
          };
        },
        loading: () => const _Spinner(),
        error: (e, st) {
          debugPrint('StatsScreen: historyProvider failed: $e\n$st');
          return _LoadError(
            'Could not load history.',
            () => ref.invalidate(historyProvider),
          );
        },
      );
}

/// One button per panel; labels shrink to fit a narrow phone.
class _PanelButtons extends StatelessWidget {
  const _PanelButtons({required this.open, required this.onOpen});

  final StatsPanel open;
  final ValueChanged<StatsPanel> onOpen;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          for (final p in StatsPanel.values) ...[
            if (p.index > 0) const SizedBox(width: 6),
            Expanded(
              child: Semantics(
                selected: p == open,
                button: true,
                child: Material(
                  color: p == open ? look.accent : look.card,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(
                      color: p == open ? look.accent : look.outline,
                    ),
                    borderRadius: BorderRadius.circular(
                      look.buttonRadius,
                    ),
                  ),
                  child: InkWell(
                    key: ValueKey('panel-${p.name}'),
                    onTap: () => onOpen(p),
                    child: Container(
                      height: 40,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          look.label(
                            p.name[0].toUpperCase() + p.name.substring(1),
                          ),
                          style: TextStyle(
                            fontFamily: look.labelFont,
                            color: p == open ? look.onAccent : look.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) => const Center(
    child: SizedBox.square(
      dimension: 28,
      child: CircularProgressIndicator(strokeWidth: 2),
    ),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError(this.message, this.retry);

  final String message;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: CyberPanel(
        rule: context.look.warn,
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: retry, child: const Text('Retry')),
          ],
        ),
      ),
    ),
  );
}

class _StatsBody extends ConsumerWidget {
  final StatsSnapshot s;
  const _StatsBody(this.s);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final mute = theme.textTheme.labelSmall?.copyWith(
      fontFamily: context.look.labelFont,
      color: context.look.mute,
      letterSpacing: 1.4,
    );
    final empty = !s.hasHistory && s.assessedLevel == null;
    void open(StatKind k) => _showTrainers(context, ref, k);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('OPERATOR', style: mute),
                  Text('STATUS', style: theme.textTheme.headlineMedium),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('LEVEL', style: mute),
                Text(
                  s.level.toString().padLeft(2, '0'),
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontFamily: context.look.labelFont,
                    color: context.look.accent,
                    height: 1,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        _Bar(
          value: s.xp,
          height: 6,
          color: empty ? context.look.mute : context.look.accent,
          label: 'XP to next level',
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (_, c) {
            final mapW = (c.maxWidth * 0.38).clamp(120.0, 170.0);
            return Row(
              children: [
                SizedBox(
                  width: mapW,
                  child: CyberPanel(
                    padding: const EdgeInsets.all(8),
                    child: AspectRatio(
                      aspectRatio: 0.5,
                      child: BodyMap(
                        stats: s.stats,
                        dimmed: empty,
                        onRegionTap: open,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      for (final k in StatKind.values)
                        _StatRow(
                          kind: k,
                          value: empty ? 0 : (s.stats[k] ?? 0),
                          weak: !empty && s.weak.contains(k),
                          muted: empty,
                          onTap: () => open(k),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        if (empty)
          CyberPanel(
            rule: context.look.outline,
            child: Text(
              'No data yet. Finish a session to power up your stats.',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFamily: context.look.labelFont,
                color: context.look.mute,
              ),
            ),
          )
        else if (s.weak.isNotEmpty)
          HazardBanner(
            child: Text.rich(
              TextSpan(
                children: [
                  // The app font has no U+26A0, so an icon carries it.
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.warning_amber,
                        size: 18,
                        color: context.look.warn,
                      ),
                    ),
                  ),
                  TextSpan(
                    text: 'IMBALANCE  ',
                    style: TextStyle(color: context.look.warn),
                  ),
                  TextSpan(text: imbalanceText(s)),
                ],
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFamily: context.look.labelFont,
                color: context.look.text,
              ),
            ),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => context.push('/generate'),
          child: const Text('Start session'),
        ),
        if (s.assessedLevel != null) ...[
          const SizedBox(height: 12),
          Builder(builder: (context) {
            // A retake already in progress continues where it left off.
            final state = ref.watch(assessmentStateProvider).value;
            final level = state is Offer ? state.level : s.assessedLevel!;
            return OutlinedButton(
              key: const ValueKey('retake-level'),
              onPressed: () => startAssessment(ref, context, level),
              child: Text(state is Offer
                  ? 'Continue starting level'
                  : 'Retake starting level'),
            );
          }),
        ],
        const SizedBox(height: 12),
        Text(
          '${s.sessionCount} ${s.sessionCount == 1 ? 'session' : 'sessions'}'
          ' in the last $kStatsLookbackDays days',
          textAlign: TextAlign.center,
          style: mute,
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final StatKind kind;
  final double value;
  final bool weak;
  final bool muted;
  final VoidCallback onTap;
  const _StatRow({
    required this.kind,
    required this.value,
    required this.weak,
    required this.muted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = muted
        ? context.look.mute
        : weak
        ? context.look.warn
        : context.look.accent;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontFamily: context.look.labelFont,
      letterSpacing: 1,
      color: muted ? context.look.mute : context.look.text,
    );
    final v = value.round();
    return Semantics(
      button: true,
      label: '${statLabel(kind)} $v${weak ? ', weak' : ''}, tap for details',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            children: [
              // Labels are all four mono chars, so they share one width.
              Text(statLabel(kind), style: style),
              const SizedBox(width: 8),
              Expanded(
                child: _Bar(value: value / 100, height: 8, color: color),
              ),
              const SizedBox(width: 8),
              // Invisible "100" fixes the number column so bars line up.
              Stack(
                alignment: Alignment.centerRight,
                children: [
                  Opacity(opacity: 0, child: Text('100', style: style)),
                  Text(
                    '$v',
                    style: style?.copyWith(
                      color: weak ? context.look.warn : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thin track with a filled fraction [value] (clamped 0..1).
class _Bar extends StatelessWidget {
  final double value;
  final double height;
  final Color color;
  final String? label;
  const _Bar({
    required this.value,
    required this.height,
    required this.color,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final v = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
    return Semantics(
      label: label,
      value: label == null ? null : '${(v * 100).round()}%',
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: context.look.ink,
          border: Border.all(color: context.look.line),
        ),
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: v,
          child: Container(
            decoration: BoxDecoration(
              color: color,
              boxShadow: [
                if (v > 0) BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Up to [limit] seed exercises that train [k] most, by stat weight.
Future<List<String>> trainersFor(WidgetRef ref, StatKind k, {int limit = 5}) async {
  final all = await ref.read(databaseProvider).exerciseDao.getAllExercises();
  final scored = [
    for (final e in all)
      if ((statWeights(e)[k] ?? 0) > 0) (e.name, statWeights(e)[k]!),
  ]..sort((a, b) {
      final byWeight = b.$2.compareTo(a.$2);
      return byWeight != 0 ? byWeight : a.$1.compareTo(b.$1);
    });
  return scored.take(limit).map((e) => e.$1).toList();
}

void _showTrainers(BuildContext context, WidgetRef ref, StatKind k) {
  final future = trainersFor(ref, k);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.look.card,
    shape: Border(top: BorderSide(color: context.look.accent, width: 2)),
    builder: (ctx) {
      final theme = Theme.of(ctx);
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.7,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'What trains ${statLabel(k)}',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<String>>(
                  future: future,
                  builder: (_, snap) {
                    if (snap.hasError) {
                      debugPrint('trainersFor($k) failed: ${snap.error}');
                      return const Text('Could not load exercises.');
                    }
                    final names = snap.data;
                    if (names == null) {
                      return const LinearProgressIndicator();
                    }
                    if (names.isEmpty) {
                      return const Text('No preset exercises train this yet.');
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final n in names)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '> ',
                                  style: TextStyle(
                                    fontFamily: context.look.labelFont,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    n,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
