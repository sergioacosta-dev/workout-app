import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/about_info.dart';
import '../../domain/owned_equipment.dart';
import '../../domain/profile_questions.dart';
import '../../providers/database_provider.dart';
import '../../theme/app_look.dart';
import '../../widgets/equipment_picker.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  String _goal = 'Stay active';
  String _why = 'General health';
  String _level = 'Beginner';
  OwnedEquipment _equipment = const OwnedEquipment();
  String _style = 'Mixed';
  String _time = '30 min';

  // After the questions: equipment, which fills "Home", then the safety note.
  int get _stepCount => _questions.length + 2;
  bool get _isEquipmentStep => _step == _questions.length;
  bool get _isSafetyStep => _step == _questions.length + 1;

  static const _questions = ProfileQuestion.values;

  String get _currentAnswer => [_goal, _why, _level, _style, _time][_step];

  void _setAnswer(String val) => setState(() {
    switch (_step) {
      case 0:
        _goal = val;
      case 1:
        _why = val;
      case 2:
        _level = val;
      case 3:
        _style = val;
      case 4:
        _time = val;
    }
  });

  Future<void> _finish() async {
    final db = ref.read(databaseProvider);
    try {
      // Home first: once a profile exists the app leaves onboarding.
      await db.placeDao.saveHome(_equipment);
      await db.userProfileDao.saveProfile(
        goal: _goal,
        why: _why,
        level: _level,
        equipment: _equipment.encode(),
        stylePref: _style,
        timePref: _time,
      );
    } catch (e, st) {
      debugPrint('Onboarding save failed: $e\n$st');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save. Please try again.')),
      );
      return;
    }
    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(value: (_step + 1) / _stepCount),
              const SizedBox(height: 40),
              Text(
                '${_step + 1} of $_stepCount',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: context.look.labelFont,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isSafetyStep
                    ? 'Train safely'
                    : _isEquipmentStep
                    ? 'What equipment do you have?'
                    : _questions[_step].text,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: _isSafetyStep
                    ? SingleChildScrollView(
                        child: Text(
                          kSafetyNote,
                          style: theme.textTheme.bodyLarge,
                        ),
                      )
                    : _isEquipmentStep
                    ? SingleChildScrollView(
                        child: EquipmentPicker(
                          initial: _equipment,
                          onChanged: (next) => _equipment = next,
                        ),
                      )
                    : ListView(
                        children: _questions[_step].options.map((opt) {
                          final selected = _currentAnswer == opt;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: selected
                                    ? theme.colorScheme.surfaceContainerHigh
                                    : null,
                                side: BorderSide(
                                  color: selected
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.outline,
                                  width: selected ? 2 : 1,
                                ),
                                foregroundColor: selected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              onPressed: () => _setAnswer(opt),
                              child: Text(opt),
                            ),
                          );
                        }).toList(),
                      ),
              ),
              Row(
                children: [
                  if (_step > 0)
                    TextButton(
                      onPressed: () => setState(() => _step--),
                      child: const Text('Back'),
                    ),
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(64, 52),
                    ),
                    onPressed: _step < _stepCount - 1
                        ? () => setState(() => _step++)
                        : _finish,
                    child: Text(
                      _step < _stepCount - 1 ? 'Next' : 'Get Started',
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
