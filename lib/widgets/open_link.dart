import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/about_providers.dart';

/// Opens [uri], telling the user if that did not work.
Future<void> openLink(BuildContext context, WidgetRef ref, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await ref.read(linkLauncherProvider)(uri);
  } catch (e, st) {
    // The scheme only: a mailto link carries the whole draft.
    debugPrint('Could not open ${uri.scheme} link: $e\n$st');
  }
  if (!opened) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not open that link.')),
    );
  }
}
