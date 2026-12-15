import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers/user_profile_provider.dart';
import 'screens/assessment/assessment_rating_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/tools/tools_screen.dart';
import 'screens/history/history_screen.dart';
import 'screens/library/exercise_detail_screen.dart';
import 'screens/library/library_screen.dart';
import 'screens/places/place_editor_screen.dart';
import 'screens/places/places_screen.dart';
import 'screens/plans/plan_detail_screen.dart';
import 'screens/plans/plans_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/settings/about_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/library/practice_screen.dart';
import 'screens/stats/stats_screen.dart';
import 'screens/generate/generate_screen.dart';
import 'screens/generate/review_workout_screen.dart';
import 'domain/session_generator.dart';
import 'screens/workout/active_workout_screen.dart';
import 'screens/workout/session_summary_screen.dart';

/// Decides the onboarding redirect. A still-loading or errored profile never
/// redirects: treating "loading" as "no profile" sent returning users back to
/// onboarding on every cold start, and nothing redirected them out again.
String? onboardingRedirect({
  required AsyncValue<bool> hasProfile,
  required String location,
}) {
  if (!hasProfile.hasValue) return null;
  final has = hasProfile.requireValue;
  if (!has && location != '/onboarding') return '/onboarding';
  if (has && location == '/onboarding') return '/';
  return null;
}

Widget assessmentRatingRoute(GoRouterState state) {
  final sessionId = int.parse(state.pathParameters['sessionId']!);
  return AssessmentRatingScreen(
    // go_router keys a page by the route pattern, so without this the next
    // level's rating reuses the previous one's State and is never asked.
    key: ValueKey(sessionId),
    sessionId: sessionId,
    level: int.tryParse(state.uri.queryParameters['level'] ?? '') ?? 1,
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _OnboardingNotifier(ref);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: notifier,
    redirect: (context, state) => onboardingRedirect(
      hasProfile: ref.read(hasCompletedOnboardingProvider),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (_, _) => const ProfileScreen(),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: '/settings/about',
        builder: (_, _) => const AboutScreen(),
      ),
      GoRoute(path: '/places', builder: (_, _) => const PlacesScreen()),
      GoRoute(path: '/plans', builder: (_, _) => const PlansScreen()),
      GoRoute(
        path: '/plans/:key',
        builder: (_, state) =>
            PlanDetailScreen(planKey: state.pathParameters['key']!),
      ),
      GoRoute(
        path: '/places/:id',
        builder: (_, state) => PlaceEditorScreen(
          placeId: int.tryParse(state.pathParameters['id']!) ?? -1,
        ),
      ),
      GoRoute(path: '/generate', builder: (_, __) => const GenerateScreen()),
      GoRoute(
        path: '/generate/review',
        builder: (_, state) =>
            ReviewWorkoutScreen(draft: state.extra as GenerateDraft),
      ),
      GoRoute(
        path: '/workout/:routineId',
        builder: (_, state) => ActiveWorkoutScreen(
          routineId: int.parse(state.pathParameters['routineId']!),
        ),
      ),
      GoRoute(
        path: '/assessment/rate/:sessionId',
        builder: (_, state) => assessmentRatingRoute(state),
      ),
      GoRoute(
        path: '/summary/:sessionId',
        builder: (_, state) => SessionSummaryScreen(
          sessionId: int.parse(state.pathParameters['sessionId']!),
        ),
      ),
      GoRoute(
        path: '/library/:id',
        builder: (_, state) => ExerciseDetailScreen(
          exerciseId: int.tryParse(state.pathParameters['id']!) ?? -1,
        ),
      ),
      GoRoute(
        path: '/library/:id/practice',
        builder: (_, state) => PracticeScreen(
          exerciseId: int.tryParse(state.pathParameters['id']!) ?? -1,
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => ScaffoldWithNav(child: child),
        routes: [
          GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/tools', builder: (_, __) => const ToolsScreen()),
          GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
          GoRoute(path: '/stats', builder: (_, _) => const StatsScreen()),
          GoRoute(path: '/library', builder: (_, _) => const LibraryScreen()),
        ],
      ),
    ],
  );
});

class _OnboardingNotifier extends ChangeNotifier {
  _OnboardingNotifier(Ref ref) {
    _subscription = ref.listen(hasCompletedOnboardingProvider, (_, __) {
      notifyListeners();
    });
  }

  late final ProviderSubscription _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}

class ScaffoldWithNav extends StatelessWidget {
  final Widget child;
  const ScaffoldWithNav({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = switch (location) {
      '/' => 0,
      '/tools' => 1,
      '/history' => 2,
      '/stats' => 3,
      '/library' => 4,
      _ => 0,
    };
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          const paths = ['/', '/tools', '/history', '/stats', '/library'];
          context.go(paths[i]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Tools',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            selectedIcon: Icon(Icons.bolt),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Library',
          ),
        ],
      ),
    );
  }
}
