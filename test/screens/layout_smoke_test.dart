import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/user_profile_provider.dart';
import 'package:workout_app/screens/generate/generate_screen.dart';
import 'package:workout_app/screens/history/history_screen.dart';
import 'package:workout_app/screens/home/home_screen.dart';
import 'package:workout_app/screens/onboarding/onboarding_screen.dart';
import 'package:workout_app/screens/tools/tools_screen.dart';
import 'package:workout_app/theme/app_theme.dart';
import 'package:workout_app/screens/profile/profile_screen.dart';

import '../support/screen_harness.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  final screens = <String, Widget>{
    'home': const HomeScreen(),
    'generate': const GenerateScreen(),
    'history': const HistoryScreen(),
    'tools': const ToolsScreen(),
    'onboarding': const OnboardingScreen(),
    'profile': const ProfileScreen(),
  };
  final themes = <String, ThemeData Function()>{
    'dark': AppTheme.dark,
  };

  for (final s in screens.entries) {
    for (final th in themes.entries) {
      testWidgets('${s.key} lays out in ${th.key} at 320x640, scale 1.3', (
        t,
      ) async {
        t.view.physicalSize = const Size(320, 640);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final db = await seededDb(t);
        final router = GoRouter(
          routes: [GoRoute(path: '/', builder: (_, _) => s.value)],
        );
        await t.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              userProfileProvider.overrideWith((ref) => Stream.value(testProfile)),
            ],
            child: MaterialApp.router(
              theme: th.value(),
              routerConfig: router,
              builder: (c, child) => MediaQuery(
                data: MediaQuery.of(
                  c,
                ).copyWith(textScaler: const TextScaler.linear(1.3)),
                child: child!,
              ),
            ),
          ),
        );
        for (var i = 0; i < 5; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 100));
        }
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
        await t.pump(Duration.zero); // drift stream cleanup timer
        await t.runAsync(db.close);
      });
    }
  }
}
