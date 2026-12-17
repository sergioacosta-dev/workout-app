import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Feedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/about_info.dart';
import '../../providers/about_providers.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';
import '../../widgets/open_link.dart';

/// Version and who made the app, with links.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = context.look;
    final text = Theme.of(context).textTheme;
    final version = ref.watch(appVersionProvider).maybeWhen(
      data: (v) => v,
      error: (_, _) => 'Unknown',
      orElse: () => '',
    );
    // Read up front: awaiting inside the tap would let a browser block the link.
    final versionName = ref.watch(appVersionProvider).value;
    final buildNumber = ref.watch(appBuildProvider).value;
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
                      onPressed: () => openLink(context, ref, website.uri),
                      child: const Text('View'),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => openLink(context, ref, email.uri),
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
                  onPressed: () => openLink(context, ref, s.uri),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(look.label('Feedback'), style: mute),
          const SizedBox(height: 8),
          for (final kind in Feedback.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CyberPanel(
                onTap: () => openLink(
                  context,
                  ref,
                  kind.mail(
                    version: [
                      versionName ?? 'Unknown',
                      if (buildNumber != null && buildNumber.isNotEmpty) '($buildNumber)',
                    ].join(' '),
                    platform: kIsWeb
                        ? 'Web (${defaultTargetPlatform.name})'
                        : defaultTargetPlatform.name,
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(child: Text(kind.label, style: text.titleMedium)),
                    Icon(Icons.mail_outline, color: look.mute),
                  ],
                ),
              ),
            ),
          SelectableText(
            'These open your email app. No email app? Write to $kEmail',
            style: text.bodySmall?.copyWith(color: look.mute),
          ),
          const SizedBox(height: 24),
          Text(look.label('Train safely'), style: mute),
          const SizedBox(height: 8),
          Text(kSafetyNote, style: text.bodyMedium),
        ],
      ),
    );
  }
}
