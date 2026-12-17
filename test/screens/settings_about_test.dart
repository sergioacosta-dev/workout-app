import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_app/domain/about_info.dart' show kSafetyNote;
import 'package:workout_app/providers/about_providers.dart';
import 'package:workout_app/providers/theme_provider.dart';
import 'package:workout_app/screens/settings/about_screen.dart';
import 'package:workout_app/screens/settings/settings_screen.dart';
import 'package:workout_app/theme/app_look.dart';
import 'package:workout_app/theme/app_theme.dart';

Future<ProviderContainer> _pump(
  WidgetTester t,
  Widget home, {
  AppThemeId theme = AppThemeId.hazard,
  double width = 360,
  double scale = 1,
  Future<bool> Function(Uri)? launcher,
  bool versionFails = false,
}) async {
  t.view.physicalSize = Size(width, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final container = ProviderContainer(
    overrides: [
      themeSaverProvider.overrideWithValue((_) async {}),
      initialThemeProvider.overrideWithValue(theme),
      linkLauncherProvider.overrideWithValue(launcher ?? (_) async => true),
      appBuildProvider.overrideWith((_) async => '7'),
      appVersionProvider.overrideWith((_) async {
        if (versionFails) throw StateError('no version');
        return '1.0.0';
      }),
    ],
  );
  addTearDown(container.dispose);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => home),
    GoRoute(path: '/settings/about', builder: (_, _) => const AboutScreen()),
  ]);
  await t.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: Consumer(
      builder: (context, ref, _) => MaterialApp.router(
        theme: AppTheme.of(ref.watch(themeIdProvider)),
        routerConfig: router,
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
    ),
  ));
  await t.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('About carries the safety note', (t) async {
    await _pump(t, const AboutScreen());
    await t.scrollUntilVisible(
      find.text(kSafetyNote),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(kSafetyNote), findsOneWidget);
  });

  group('Settings', () {
    testWidgets('shows three themes with the current one selected', (t) async {
      await _pump(t, const SettingsScreen());
      for (final id in AppThemeId.values) {
        expect(find.text(id.label), findsOneWidget);
        expect(find.text(id.subtitle), findsOneWidget);
      }
      bool selected(AppThemeId id) => t
          .getSemantics(find.byKey(ValueKey('theme-${id.name}')))
          .flagsCollection
          .isSelected ==
          Tristate.isTrue;
      expect(selected(AppThemeId.hazard), isTrue);
      expect(selected(AppThemeId.blush), isFalse);
    });

    testWidgets('a theme card is named and can be activated by a screen reader',
        (t) async {
      final h = t.ensureSemantics();
      final c = await _pump(t, const SettingsScreen());
      final node = t.getSemantics(find.byKey(const ValueKey('theme-blush')));
      expect(node.label, 'Blush, Soft and light');
      t.semantics.tap(find.semantics.byLabel('Blush, Soft and light'));
      await t.pumpAndSettle();
      expect(c.read(themeIdProvider), AppThemeId.blush);
      h.dispose();
    });

    testWidgets('tapping Blush switches the theme', (t) async {
      final c = await _pump(t, const SettingsScreen());
      await t.tap(find.byKey(const ValueKey('theme-blush')));
      await t.pumpAndSettle();
      expect(c.read(themeIdProvider), AppThemeId.blush);
      expect(
        t.getSemantics(find.byKey(const ValueKey('theme-blush')))
            .flagsCollection.isSelected,
        Tristate.isTrue,
      );
    });

    testWidgets('About this app opens About', (t) async {
      await _pump(t, const SettingsScreen());
      await t.tap(find.text('About this app'));
      await t.pumpAndSettle();
      expect(find.text('Software Engineer'), findsOneWidget);
    });
  });

  group('Feedback', () {
    for (final (row, subject, prompt) in [
      ('Report a bug', 'Workout%20bug%20report', 'What%20happened'),
      ('Suggest a feature', 'Workout%20feature%20idea', 'Your%20idea'),
    ]) {
      testWidgets('$row opens a pre-filled email', (t) async {
        final opened = <Uri>[];
        await _pump(t, const AboutScreen(), launcher: (u) async {
          opened.add(u);
          return true;
        });
        await t.ensureVisible(find.text(row));
        await t.tap(find.text(row));
        await t.pump();
        final link = opened.single.toString();
        expect(
          link,
          startsWith('mailto:sergioacosta.dev@gmail.com?subject=$subject&body='),
        );
        expect(link, contains(prompt));
        expect(link, contains('App%20version%3A%201.0.0%20(7)'));
        expect(link, isNot(contains('+')));
      });
    }

    testWidgets('a failed launch shows a message', (t) async {
      await _pump(t, const AboutScreen(), launcher: (_) async => false);
      await t.ensureVisible(find.text('Report a bug'));
      await t.tap(find.text('Report a bug'));
      await t.pump();
      expect(find.text('Could not open that link.'), findsOneWidget);
    });

    testWidgets('the address is shown for people with no email app', (t) async {
      await _pump(t, const AboutScreen());
      await t.drag(find.byType(ListView), const Offset(0, -600));
      await t.pump();
      expect(
        find.textContaining('Write to sergioacosta.dev@gmail.com'),
        findsOneWidget,
      );
    });
  });

  group('About', () {
    testWidgets('shows who made it and 7 social chips', (t) async {
      await _pump(t, const AboutScreen());
      expect(find.text('Workout'), findsOneWidget);
      expect(find.text('1.0.0'), findsOneWidget);
      expect(find.text('Sergio Acosta'), findsOneWidget);
      expect(find.text('Software Engineer'), findsOneWidget);
      expect(find.text('Website'), findsOneWidget);
      expect(find.text('View'), findsOneWidget);
      expect(find.text('sergioacosta.dev@gmail.com'), findsOneWidget);
      expect(find.byType(ActionChip), findsNWidgets(7));
    });

    testWidgets('a chip opens its exact link', (t) async {
      final opened = <Uri>[];
      await _pump(t, const AboutScreen(), launcher: (u) async {
        opened.add(u);
        return true;
      });
      await t.tap(find.widgetWithText(ActionChip, 'GitHub'));
      await t.tap(find.text('View'));
      await t.tap(find.text('sergioacosta.dev@gmail.com'));
      await t.pump();
      expect(opened, [
        Uri.parse('https://github.com/sergioacosta-dev'),
        Uri.parse('https://portfolio-eosin-theta-69.vercel.app'),
        Uri.parse('mailto:sergioacosta.dev@gmail.com'),
      ]);
    });

    for (final (name, launcher) in <(String, Future<bool> Function(Uri))>[
      ('returns false', (_) async => false),
      ('throws', (_) async => throw StateError('no app')),
    ]) {
      testWidgets('a launcher that $name shows a message', (t) async {
        await _pump(t, const AboutScreen(), launcher: launcher);
        await t.tap(find.widgetWithText(ActionChip, 'X'));
        await t.pump();
        expect(find.text('Could not open that link.'), findsOneWidget);
      });
    }

    testWidgets('an unreadable version shows Unknown', (t) async {
      await _pump(t, const AboutScreen(), versionFails: true);
      expect(find.text('Unknown'), findsOneWidget);
    });
  });

  for (final id in AppThemeId.values) {
    for (final (name, w) in [('settings', const SettingsScreen()), ('about', const AboutScreen())]) {
      testWidgets('$name fits at 320 px, scale 1.3, ${id.name}', (t) async {
        await _pump(t, w, theme: id, width: 320, scale: 1.3);
        expect(t.takeException(), isNull);
      });
    }
  }
}
