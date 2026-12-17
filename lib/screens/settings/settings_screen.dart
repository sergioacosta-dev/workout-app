import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/theme_provider.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';
import 'backup_section.dart';

/// Pick a theme; the choice applies at once and is remembered.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(themeIdProvider);
    final look = context.look;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            look.label('Theme'),
            style: text.bodySmall?.copyWith(
              fontFamily: look.labelFont,
              color: look.mute,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          for (final id in AppThemeId.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ThemeCard(id: id, selected: id == current),
            ),
          const SizedBox(height: 8),
          CyberPanel(
            onTap: () => context.push('/settings/about'),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text('About this app', style: text.titleMedium),
                ),
                Icon(Icons.chevron_right, color: look.mute),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const BackupSection(),
        ],
      ),
    );
  }
}

class _ThemeCard extends ConsumerWidget {
  const _ThemeCard({required this.id, required this.selected});

  final AppThemeId id;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = context.look;
    final text = Theme.of(context).textTheme;
    void pick() => ref.read(themeIdProvider.notifier).set(id);
    return Semantics(
      key: ValueKey('theme-${id.name}'),
      label: '${id.label}, ${id.subtitle}',
      selected: selected,
      button: true,
      onTap: pick,
      child: ExcludeSemantics(
        child: CyberPanel(
          rule: selected ? look.accent : null,
          onTap: pick,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _Swatch(AppLook.of(id)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(id.label, style: text.titleMedium),
                    Text(
                      id.subtitle,
                      style: text.bodySmall?.copyWith(color: look.mute),
                    ),
                  ],
                ),
              ),
              if (selected) Icon(Icons.check_circle, color: look.accent),
            ],
          ),
        ),
      ),
    );
  }
}

/// A theme in miniature: its background over an accent strip.
class _Swatch extends StatelessWidget {
  const _Swatch(this.look);

  final AppLook look;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(look.buttonRadius > 0 ? 6 : 0),
    child: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: look.ink,
        border: Border.all(color: look.line),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(height: 10, color: look.accent),
      ),
    ),
  );
}
