import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/database.dart';
import '../../domain/profile_questions.dart';
import '../../providers/database_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';
import '../places/places_screen.dart';

String _answerOf(UserProfileTableData profile, ProfileQuestion question) =>
    switch (question) {
      ProfileQuestion.goal => profile.goal,
      ProfileQuestion.why => profile.why,
      ProfileQuestion.level => profile.level,
      ProfileQuestion.style => profile.stylePref,
      ProfileQuestion.time => profile.timePref,
    };

/// The training answers and workout places, each editable in place.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    ProfileQuestion question,
    String current,
  ) async {
    final dao = ref.read(databaseProvider).userProfileDao;
    final messenger = ScaffoldMessenger.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AnswerSheet(question: question, current: current),
    );
    if (picked == null || picked == current) return;
    try {
      await dao.updateAnswer(question, picked);
    } catch (e, st) {
      debugPrint('Profile save failed: $e\n$st');
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(userProfileProvider);
    final profile = state.value;
    final label = theme.textTheme.bodySmall?.copyWith(
      fontFamily: context.look.labelFont,
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: profile == null
          ? Center(
              // Riverpod retries a failed provider and reports it as loading,
              // so the error has to be checked as well.
              child: state.isLoading && !state.hasError
                  ? const CircularProgressIndicator()
                  : const Text('Could not load your profile.'),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('YOUR TRAINING', style: label),
                const SizedBox(height: 8),
                for (final question in ProfileQuestion.values) ...[
                  CyberPanel(
                    onTap: () => _change(
                      context,
                      ref,
                      question,
                      _answerOf(profile, question),
                    ),
                    child: Row(
                      children: [
                        Text(
                          question.label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _answerOf(profile, question),
                            textAlign: TextAlign.end,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 16),
                Text('WORKOUT LOCATIONS', style: label),
                const SizedBox(height: 8),
                const PlacesList(),
              ],
            ),
    );
  }
}

/// Pops the tapped option; dismissing pops nothing.
class _AnswerSheet extends StatelessWidget {
  const _AnswerSheet({required this.question, required this.current});

  final ProfileQuestion question;
  final String current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(question.text, style: theme.textTheme.headlineSmall),
          ),
          const SizedBox(height: 8),
          for (final option in question.options)
            ListTile(
              title: Text(option),
              selected: option == current,
              trailing: option == current ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, option),
            ),
        ],
      ),
    );
  }
}
