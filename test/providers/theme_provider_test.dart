import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_app/providers/theme_provider.dart';
import 'package:workout_app/theme/app_look.dart';
import 'package:workout_app/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('loadSavedTheme', () {
    test('nothing saved is hazard', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await loadSavedTheme(), AppThemeId.hazard);
    });

    test('a saved name comes back', () async {
      SharedPreferences.setMockInitialValues({'theme': 'minimal'});
      expect(await loadSavedTheme(), AppThemeId.minimal);
    });

    test('an unknown or empty value is hazard', () async {
      for (final bad in ['bogus', '']) {
        SharedPreferences.setMockInitialValues({'theme': bad});
        expect(await loadSavedTheme(), AppThemeId.hazard, reason: '"$bad"');
      }
    });
  });

  group('themeIdProvider', () {
    test('starts from the initial theme', () {
      final c = ProviderContainer(
        overrides: [initialThemeProvider.overrideWithValue(AppThemeId.blush)],
      );
      addTearDown(c.dispose);
      expect(c.read(themeIdProvider), AppThemeId.blush);
    });

    test('set changes the state at once and is remembered', () async {
      SharedPreferences.setMockInitialValues({});
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final done = c.read(themeIdProvider.notifier).set(AppThemeId.blush);
      expect(c.read(themeIdProvider), AppThemeId.blush);
      await done;
      expect(await loadSavedTheme(), AppThemeId.blush);
    });

    test('a failing save still applies the theme and does not throw',
        () async {
      final c = ProviderContainer(
        overrides: [
          themeSaverProvider.overrideWithValue((_) => throw StateError('disk')),
        ],
      );
      addTearDown(c.dispose);
      await c.read(themeIdProvider.notifier).set(AppThemeId.blush);
      expect(c.read(themeIdProvider), AppThemeId.blush);
    });
  });

  testWidgets('the app theme follows the provider', (t) async {
    final container = ProviderContainer(
      overrides: [themeSaverProvider.overrideWithValue((_) async {})],
    );
    addTearDown(container.dispose);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: AppTheme.of(ref.watch(themeIdProvider)),
            home: const Scaffold(body: SizedBox.expand()),
          ),
        ),
      ),
    );
    expect(Theme.of(t.element(find.byType(Scaffold))).scaffoldBackgroundColor,
        AppLook.hazard.ink);
    await container.read(themeIdProvider.notifier).set(AppThemeId.minimal);
    await t.pumpAndSettle(); // the theme change animates
    expect(Theme.of(t.element(find.byType(Scaffold))).scaffoldBackgroundColor,
        const Color(0xFFFFFFFF));
  });
}
