import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers/database_provider.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class WorkoutApp extends ConsumerWidget {
  const WorkoutApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seed = ref.watch(seedProvider);

    return seed.when(
      data: (_) => _RoutedApp(router: ref.watch(routerProvider)),
      loading: () => MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      error: (e, _) => MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: Scaffold(body: Center(child: Text('Failed to load: $e'))),
      ),
    );
  }
}

class _RoutedApp extends StatelessWidget {
  final GoRouter router;
  const _RoutedApp({required this.router});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Workout App',
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    routerConfig: router,
  );
}
