import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_look.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers/activity_providers.dart';
import 'providers/database_provider.dart';
import 'providers/stats_provider.dart';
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

class _RoutedApp extends ConsumerStatefulWidget {
  final GoRouter router;
  const _RoutedApp({required this.router});

  @override
  ConsumerState<_RoutedApp> createState() => _RoutedAppState();
}

class _RoutedAppState extends ConsumerState<_RoutedApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Stats decay and "today" move on while the app sits in the background.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref
        ..invalidate(statsProvider)
        ..invalidate(weekActivityProvider)
        ..invalidate(lastWorkoutProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Workout App',
    theme: AppTheme.of(ref.watch(themeIdProvider)),
    routerConfig: widget.router,
    // Screens without an AppBar still need readable status bar icons.
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppLook.of(ref.watch(themeIdProvider)).overlayStyle,
      child: child!,
    ),
  );
}
