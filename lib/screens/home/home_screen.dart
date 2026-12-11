import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../plans/plan_home_card.dart';
import '../../providers/database_provider.dart';
import '../../domain/week_dots.dart';
import '../../providers/activity_providers.dart';
import '../../providers/routine_providers.dart';
import '../../providers/stats_provider.dart';
import '../stats/stats_screen.dart' show weakNames;
import '../../theme/app_theme.dart';
import '../../widgets/cyber_panel.dart';
import '../../widgets/routine_card.dart';
import '../../widgets/starting_level_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // Dismissible expects its item gone from the list by the time onDismissed
  // returns; ref.invalidate() only kicks off an async refetch, so without
  // this, the same-keyed Dismissible is still in the tree on the next frame
  // and Flutter's own assertion trips ("A dismissed Dismissible widget is
  // still part of the tree"). Hiding the id locally, synchronously, removes
  // it from the tree immediately; the provider refetch still runs in the
  // background and is the actual source of truth once it resolves.
  final _hiddenRoutineIds = <int>{};

  static String _greeting(int hour) => hour < 12
      ? 'Good morning'
      : hour < 18
          ? 'Good afternoon'
          : 'Good evening';

  @override
  Widget build(BuildContext context) {
    final myRoutines = ref.watch(myRoutinesProvider);
    final week = ref.watch(weekActivityProvider);
    final last = ref.watch(lastWorkoutProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(_greeting(DateTime.now().hour),
                      style: theme.textTheme.headlineMedium),
                ),
                IconButton(
                  icon: const Icon(Icons.person_outline),
                  tooltip: 'Profile',
                  constraints:
                      const BoxConstraints.tightFor(width: 48, height: 48),
                  onPressed: () => context.push('/profile'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            week.maybeWhen(
              data: (days) => _WeekDots(days: days),
              orElse: () => const SizedBox(height: 40),
            ),
            const SizedBox(height: 16),
            const StartingLevelCard(),
            // Loading or error: no alert.
            if (ref.watch(statsProvider).value case final s?
                when s.hasHistory && s.weak.isNotEmpty) ...[
              CyberPanel(
                onTap: () => context.go('/stats'),
                rule: AppPalette.warn,
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, color: AppPalette.warn),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${weakNames(s.weak.take(2).toList())} '
                        '${s.weak.length == 1 ? 'is' : 'are'} lagging',
                        semanticsLabel: '${weakNames(s.weak.take(2).toList())}'
                            ' lagging, tap for details',
                        style: theme.textTheme.bodyMedium?.copyWith(
                            fontFamily: AppTheme.mono, color: AppPalette.text),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppPalette.mute),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            CyberPanel(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('New workout', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.push('/generate'),
                    child: const Text('Generate'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const PlanHomeCard(),
            if (last.value case final l?) ...[
              const SizedBox(height: 8),
              CyberPanel(
                onTap: () => context.push('/workout/${l.routine.id}'),
                rule: AppPalette.secondary,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.replay, color: theme.colorScheme.secondary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Repeat last',
                              style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant)),
                          Text(l.routine.name,
                              style: theme.textTheme.titleMedium,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                          Text('${l.routine.estimatedMinutes} min',
                              style: theme.textTheme.bodySmall?.copyWith(
                                  fontFamily: AppTheme.mono,
                                  color: theme.colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text('Saved routines', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            myRoutines.when(
              data: (routines) {
                final visible = routines
                    .where((r) => !_hiddenRoutineIds.contains(r.id))
                    .toList();
                return visible.isEmpty
                    ? const CyberPanel(
                        rule: AppPalette.line,
                        child: Text(
                          'No saved routines yet. Generate one and save it.',
                        ),
                      )
                    : Column(
                        children: visible
                            .map(
                              (r) => RoutineCard(
                                routine: r,
                                onDelete: () async {
                                  setState(() => _hiddenRoutineIds.add(r.id));
                                  await ref
                                      .read(databaseProvider)
                                      .routineDao
                                      .deleteRoutine(r.id);
                                  ref.invalidate(myRoutinesProvider);
                                  // Deleting a routine cascades its sessions.
                                  ref.invalidate(lastWorkoutProvider);
                                  ref.invalidate(weekActivityProvider);
                                  ref.invalidate(statsProvider);
                                },
                              ),
                            )
                            .toList(),
                      );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekDots extends StatelessWidget {
  const _WeekDots({required this.days});
  final List<WeekDay> days;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final d in days)
          Semantics(
            label: '${d.label}${d.trained ? ', trained' : ''}${d.isToday ? ', today' : ''}',
            excludeSemantics: true,
            child: Column(
              children: [
                Text(d.label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontFamily: AppTheme.mono,
                        color: d.isToday
                            ? scheme.primary
                            : scheme.onSurfaceVariant)),
                const SizedBox(height: 6),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    // trained = filled green; today = amber outline;
                    // today + trained = green fill, amber outline.
                    color: d.trained ? scheme.tertiary : scheme.surface,
                    border: Border.all(
                        color: d.isToday
                            ? scheme.primary
                            : d.trained
                                ? scheme.tertiary
                                : AppPalette.line,
                        width: 2),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
