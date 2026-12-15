import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'providers/theme_provider.dart';
import 'services/practice_cues.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initPlatform();
  // Read first so the very first frame already has the saved theme.
  final theme = await loadSavedTheme();
  runApp(
    ProviderScope(
      overrides: [initialThemeProvider.overrideWithValue(theme)],
      child: const WorkoutApp(),
    ),
  );
}
