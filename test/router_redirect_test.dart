import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/user_profile_provider.dart';
import 'package:workout_app/router.dart';
import 'package:workout_app/screens/stats/stats_screen.dart';
import 'package:workout_app/theme/app_theme.dart';

void main() {
  test('loading profile never redirects', () {
    const loading = AsyncLoading<bool>();
    expect(onboardingRedirect(hasProfile: loading, location: '/'), isNull);
    expect(onboardingRedirect(hasProfile: loading, location: '/onboarding'), isNull);
  });

  test('errored profile never redirects', () {
    final error = AsyncError<bool>(Exception('x'), StackTrace.empty);
    expect(onboardingRedirect(hasProfile: error, location: '/'), isNull);
  });

  test('no profile redirects to onboarding', () {
    const none = AsyncData(false);
    expect(onboardingRedirect(hasProfile: none, location: '/'), '/onboarding');
    expect(onboardingRedirect(hasProfile: none, location: '/onboarding'), isNull);
  });

  test('existing profile on onboarding goes home', () {
    const has = AsyncData(true);
    expect(onboardingRedirect(hasProfile: has, location: '/onboarding'), '/');
    expect(onboardingRedirect(hasProfile: has, location: '/'), isNull);
    expect(onboardingRedirect(hasProfile: has, location: '/profile'), isNull);
  });

  testWidgets('/stats selects the fourth nav destination', (t) async {
    late AppDatabase db;
    await t.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });
    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      hasCompletedOnboardingProvider.overrideWithValue(const AsyncData(true)),
    ]);
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await t.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(theme: AppTheme.dark(), routerConfig: router),
    ));
    router.go('/stats');
    for (var i = 0; i < 5; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump(const Duration(milliseconds: 100));
    }
    final bar = t.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.destinations, hasLength(5));
    expect(bar.selectedIndex, 3);
    expect(find.byType(StatsScreen), findsOneWidget);
    await t.tap(find.text('Home'));
    await t.pump();
    expect(t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 0);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(db.close);
  });
}
