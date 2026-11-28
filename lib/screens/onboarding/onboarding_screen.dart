import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/owned_equipment.dart';
import '../../providers/database_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/equipment_picker.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  /// When true, answers are pre-filled from the saved profile and finishing
  /// returns to the previous screen instead of replacing the route.
  const OnboardingScreen({super.key, this.editing = false});
  final bool editing;
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  String _goal = 'Stay active';
  String _why = 'General health';
  String _level = 'Beginner';
  OwnedEquipment _equipment = const OwnedEquipment();
  // No longer read (equipment lives in places); saved back unchanged.
  String _profileEquipment = '';
  String _style = 'Mixed';
  String _time = '30 min';

  @override
  void initState() {
    super.initState();
    final p = widget.editing ? ref.read(userProfileProvider).value : null;
    if (p != null) {
      _goal = p.goal;
      _why = p.why;
      _level = p.level;
      _style = p.stylePref;
      _time = p.timePref;
      _profileEquipment = p.equipment;
    }
  }

  // First run ends with an equipment step (it fills "Home"); editing leaves
  // equipment to the Places screen.
  int get _stepCount => _questions.length + (widget.editing ? 0 : 1);
  bool get _isEquipmentStep => _step == _questions.length;

  final _questions = const [
    _Question('What is your goal?', [
      'Build muscle',
      'Lose weight',
      'Improve endurance',
      'Stay active',
      'Reduce stress',
      'Improve flexibility',
    ]),
    _Question('Why are you working out?', [
      'General health',
      'Sport performance',
      'Aesthetic',
      'Rehabilitation',
      'Mental wellness',
      'Event prep',
    ]),
    _Question('What is your fitness level?', [
      'Beginner',
      'Intermediate',
      'Advanced',
    ]),
    _Question('What style do you prefer?', [
      'Weightlifting',
      'Cardio',
      'HIIT',
      'Yoga',
      'Stretching',
      'Mixed',
    ]),
    _Question('How long per session?', [
      '15 min',
      '30 min',
      '45 min',
      '60 min+',
    ]),
  ];

  String get _currentAnswer =>
      _isEquipmentStep ? '' : [_goal, _why, _level, _style, _time][_step];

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
      if (!widget.editing) await db.placeDao.saveHome(_equipment);
      await db.userProfileDao.saveProfile(
        goal: _goal,
        why: _why,
        level: _level,
        equipment: widget.editing ? _profileEquipment : _equipment.encode(),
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
    widget.editing ? context.pop() : context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: widget.editing
          ? AppBar(
              title: const Text('Edit profile'),
              actions: [
                  TextButton(
                    onPressed: () => context.push('/places'),
                    child: const Text('Equipment'),
                  ),
              ],
            )
          : null,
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
                  fontFamily: AppTheme.mono,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isEquipmentStep
                    ? 'What equipment do you have?'
                    : _questions[_step].text,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: _isEquipmentStep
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
                      _step < _stepCount - 1
                          ? 'Next'
                          : (widget.editing ? 'Save' : 'Get Started'),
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

class _Question {
  final String text;
  final List<String> options;
  const _Question(this.text, this.options);
}
