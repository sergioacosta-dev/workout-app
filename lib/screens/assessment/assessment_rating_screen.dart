import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/assessment_ladder.dart';
import '../../providers/assessment_providers.dart';
import '../../providers/database_provider.dart';
import '../../providers/stats_provider.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';

const _labels = ['Too easy', 'Easy', 'Just right', 'Hard', 'Barely finished'];

/// After an assessment workout: rate how it felt, then see the next level to
/// try or the level that settled.
class AssessmentRatingScreen extends ConsumerStatefulWidget {
  const AssessmentRatingScreen({
    super.key,
    required this.sessionId,
    required this.level,
  });

  final int sessionId;
  final int level;

  @override
  ConsumerState<AssessmentRatingScreen> createState() =>
      _AssessmentRatingScreenState();
}

class _AssessmentRatingScreenState
    extends ConsumerState<AssessmentRatingScreen> {
  bool _saving = false;
  LadderStep? _step;

  Future<void> _rate(int rating) async {
    if (_saving || _step != null) return;
    setState(() => _saving = true);
    try {
      final dao = ref.read(databaseProvider).assessmentDao;
      final run = await dao.currentRun();
      final step = nextStep([
        for (final r in run) AssessmentAttempt(r.level, r.rating),
        AssessmentAttempt(widget.level, rating),
      ]);
      await dao.insertAttempt(
        level: widget.level,
        rating: rating,
        settled: step.settledLevel != null,
      );
      ref.invalidate(assessmentStateProvider);
      ref.invalidate(statsProvider);
      if (mounted) setState(() => _step = step);
    } catch (e, st) {
      debugPrint('AssessmentRatingScreen._rate failed: $e\n$st');
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save your rating.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final step = _step;
    // Back must not close the app and lose the unsaved rating: it is blocked
    // until a rating is saved, then it goes home.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_step != null) {
          context.go('/');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Rate the workout to continue.')),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text('Level ${widget.level}'),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children:
                step == null ? _ratingView(theme) : _resultView(theme, step),
          ),
        ),
      ),
    );
  }

  List<Widget> _ratingView(ThemeData theme) => [
    Text('How did that feel?', style: theme.textTheme.headlineSmall),
    const SizedBox(height: 8),
    Text(
      'Rate the whole workout.',
      style: theme.textTheme.bodyMedium?.copyWith(color: context.look.mute),
    ),
    const SizedBox(height: 24),
    for (var i = 0; i < _labels.length; i++) ...[
      OutlinedButton(
        key: ValueKey('rate-${i + 1}'),
        onPressed: _saving ? null : () => _rate(i + 1),
        child: Text(_labels[i]),
      ),
      const SizedBox(height: 12),
    ],
  ];

  List<Widget> _resultView(ThemeData theme, LadderStep step) {
    final settled = step.settledLevel;
    if (settled != null) {
      final start = kStartingStat[settled]!.round();
      return [
        Text('Your level: $settled', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 16),
        CyberPanel(
          child: Text(
            'Your stats start at $start. Train to raise them. They fade if '
            'you stop, so keep logging workouts.',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => context.go('/'),
          child: const Text('Done'),
        ),
      ];
    }
    final next = step.nextLevel!;
    final easier = next < widget.level;
    return [
      Text(
        easier ? 'Next: an easier workout' : 'Next: Level $next',
        style: theme.textTheme.headlineMedium,
      ),
      const SizedBox(height: 16),
      CyberPanel(
        child: Text(
          easier
              ? 'That was hard, so Level $next is a better fit to try.'
              : 'That was easy, so try Level $next to find where it gets challenging.',
          style: theme.textTheme.bodyMedium,
        ),
      ),
      const SizedBox(height: 24),
      FilledButton(
        onPressed: () => startAssessment(ref, context, next),
        child: Text('Start Level $next'),
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: () => context.go('/'),
        child: const Text('Not now'),
      ),
    ];
  }
}
