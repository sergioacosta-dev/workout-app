import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_look.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers/database_provider.dart';
import 'providers/theme_provider.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class WorkoutApp extends ConsumerWidget {
  const WorkoutApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seed = ref.watch(seedProvider);
    final theme = AppTheme.of(ref.watch(themeIdProvider));

    return seed.when(
      data: (_) => _RoutedApp(router: ref.watch(routerProvider)),
      loading: () => MaterialApp(
        theme: theme,
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      error: (e, _) => MaterialApp(
        theme: theme,
        home: Scaffold(body: Center(child: Text('Failed to load: $e'))),
      ),
    );
  }
}

class _RoutedApp extends ConsumerWidget {
  final GoRouter router;
  const _RoutedApp({required this.router});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Workout App',
    theme: AppTheme.of(ref.watch(themeIdProvider)),
    routerConfig: router,
    // Screens without an AppBar still need readable status bar icons.
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppLook.of(ref.watch(themeIdProvider)).overlayStyle,
      child: child!,
    ),
  );
}
