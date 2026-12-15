import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/about_info.dart';
import '../../providers/about_providers.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';

/// Version and who made the app, with links.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, AboutLink link) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await ref.read(linkLauncherProvider)(link.uri);
    } catch (e, st) {
      debugPrint('Could not open ${link.label}: $e\n$st');
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open that link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = context.look;
    final text = Theme.of(context).textTheme;
    final version = ref.watch(appVersionProvider).maybeWhen(
      data: (v) => v,
      error: (_, _) => 'Unknown',
      orElse: () => '',
    );
    final website = kAboutLinks.first;
    final email = kAboutLinks[1];
    final socials = kAboutLinks.skip(2);
    final mute = text.bodySmall?.copyWith(
      fontFamily: look.labelFont,
      color: look.mute,
      letterSpacing: 1.4,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('About this app')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(kAppName, style: text.headlineMedium),
          Text(version, style: text.bodyMedium?.copyWith(color: look.mute)),
          const SizedBox(height: 24),
          Text(look.label('Made by'), style: mute),
          Text(kMadeBy, style: text.titleLarge),
          Text(kRole, style: text.bodyMedium?.copyWith(color: look.mute)),
          const SizedBox(height: 16),
          CyberPanel(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Text(website.label)),
                    TextButton(
                      onPressed: () => _open(context, ref, website),
                      child: const Text('View'),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => _open(context, ref, email),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            email.uri.path,
                            style: text.bodyMedium?.copyWith(color: look.accent),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(look.label('Find me'), style: mute),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in socials)
                ActionChip(
                  label: Text(s.label),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(look.chipRadius),
                  ),
                  onPressed: () => _open(context, ref, s),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
