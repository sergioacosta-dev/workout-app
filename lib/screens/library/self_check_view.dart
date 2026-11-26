import 'package:flutter/material.dart';

import '../../domain/coaching.dart';
import '../../theme/app_theme.dart';
import '../../widgets/cyber_panel.dart';

/// Yes/no questions drawn from the common mistakes. Answers are not saved.
class SelfCheckView extends StatefulWidget {
  const SelfCheckView({
    super.key,
    required this.mistakes,
    required this.onAgain,
    required this.onDone,
  });

  final List<CoachingMistake> mistakes;
  final VoidCallback onAgain;
  final VoidCallback onDone;

  @override
  State<SelfCheckView> createState() => _SelfCheckViewState();
}

class _SelfCheckViewState extends State<SelfCheckView> {
  Map<int, bool> _answers = const {};

  Widget _answer(int i, bool yes) => ChoiceChip(
    key: ValueKey('check-$i-${yes ? 'yes' : 'no'}'),
    label: Text(yes ? 'Yes' : 'No'),
    selected: _answers[i] == yes,
    onSelected: (_) => setState(() => _answers = {..._answers, i: yes}),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('How did it go?', style: text.titleLarge),
              for (final (i, m) in widget.mistakes.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: CyberPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.question, style: text.titleMedium),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [_answer(i, true), _answer(i, false)],
                        ),
                        if (_answers[i] == false) ...[
                          const SizedBox(height: 8),
                          Text(
                            m.fix,
                            style: const TextStyle(color: AppPalette.accent),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onAgain,
                  child: const Text('Practice again'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: widget.onDone,
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
