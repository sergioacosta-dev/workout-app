import 'package:flutter/material.dart';
import '../theme/app_look.dart';
import 'cyber_panel.dart';

/// Large, high-contrast instruction naming the dumbbell to use, so a tired
/// user never has to remember which weight is right.
class DumbbellPrompt extends StatelessWidget {
  const DumbbellPrompt({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    key: const ValueKey('dumbbell-prompt'),
    label: text,
    excludeSemantics: true,
    child: SizedBox(
      width: double.infinity,
      child: CyberPanel(
        rule: context.look.accent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Text(
          text,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: context.look.accent,
            letterSpacing: 1.2,
          ),
        ),
      ),
    ),
  );
}
