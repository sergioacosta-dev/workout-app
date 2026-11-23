import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/screens/home/home_screen.dart';
import 'package:workout_app/screens/tools/tools_screen.dart';

import '../support/screen_harness.dart';

const _longName = 'Seated hamstring stretch with towel!!'; // 40 chars

void main() {
  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  testWidgets('harness writes a non-empty PNG for Home', (t) async {
    final db = await seededDb(t);
    await pumpScreen(t, const HomeScreen(), db: db, shot: 'home');
    expect(File('build/screens/home.png').lengthSync(), greaterThan(5000));
    await t.pumpWidget(const SizedBox());
    await t.runAsync(db.close);
  });

  group('Tools', () {
    // Task 3 fixes the Tools layout; entries that overflow today are skipped.
    // Key: '<state> <width>x<scale>'.
    const knownBroken = <String>{};

    final sizes = [
      for (final (w, scale) in kScreenMatrix) (w, 800.0, scale),
      ...kShortScreenMatrix,
    ];
    for (final (w, h, scale) in sizes) {
      final tag = '${w.toInt()}x${h.toInt()}x$scale';

      Future<void> run(
        WidgetTester t,
        String state,
        Future<void> Function(WidgetTester) setup,
        void Function(WidgetTester) verify, {
        Future<void> Function(WidgetTester)? after,
      }) async {
        final db = await seededDb(t);
        await pumpScreen(
          t,
          const ToolsScreen(),
          db: db,
          size: Size(w, h),
          textScale: scale,
          shell: true,
        );
        await setup(t);
        await settle(t);
        expect(t.takeException(), isNull);
        verify(t);
        await shoot(t, 'tools-$state-$tag');
        if (after != null) await after(t);
        await t.pumpWidget(const SizedBox()); // disposes the drill Timer
        await t.runAsync(db.close);
      }

      bool skipFor(String s) => knownBroken.contains('$s $tag');

      testWidgets('drill idle $tag', (t) async {
        await run(t, 'drill-idle', (_) async {}, (_) {
          expect(find.text('Start'), findsOneWidget);
          expect(find.text('ROUNDS'), findsOneWidget);
        });
      }, skip: skipFor('drill-idle'));

      testWidgets('drill running $tag', (t) async {
        await run(
          t,
          'drill-running',
          (t) async {
            await t.tap(find.text('Start'));
            await t.pump(const Duration(seconds: 1));
          },
          (_) {
            expect(find.text('WORK'), findsOneWidget);
            expect(find.text('Pause'), findsOneWidget);
            expect(find.text('Start'), findsNothing);
          },
        );
      }, skip: skipFor('drill-running'));

      testWidgets('stretch six items $tag', (t) async {
        await run(
          t,
          'stretch-six',
          (t) async {
            await t.tap(find.text('Stretch Timer'));
            await t.pumpAndSettle();
            for (var i = 0; i < 6; i++) {
              await t.enterText(
                find.byType(TextField),
                i == 3 ? _longName : 'Stretch $i',
              );
              await t.tap(find.byIcon(Icons.add_circle));
              await t.pump();
            }
          },
          (t) {
            for (final n in [
              'Stretch 0',
              'Stretch 1',
              'Stretch 2',
              'Stretch 4',
              'Stretch 5',
            ]) {
              expect(find.text(n, skipOffstage: false), findsOneWidget);
            }
            expect(find.text(_longName, skipOffstage: false), findsOneWidget);
            expect(find.text('Start Sequence'), findsOneWidget);
          },
        );
      }, skip: skipFor('stretch-six'));

      Future<void> addStretches(WidgetTester t, {String? first}) async {
        await t.tap(find.text('Stretch Timer'));
        await t.pumpAndSettle();
        for (var i = 0; i < 3; i++) {
          await t.enterText(
            find.byType(TextField),
            i == 0 ? (first ?? 'Stretch 0') : 'Stretch $i',
          );
          await t.tap(find.byIcon(Icons.add_circle));
          await t.pump();
        }
      }

      testWidgets('drill done $tag', (t) async {
        await run(
          t,
          'drill-done',
          (t) async {
            await t.tap(find.text('Start'));
            await t.pump(const Duration(seconds: 700));
          },
          (_) {
            expect(find.text('DONE'), findsOneWidget);
            expect(find.text('Reset'), findsOneWidget);
          },
        );
      });

      testWidgets('stretch running long name $tag', (t) async {
        await run(
          t,
          'stretch-running',
          (t) async {
            await addStretches(t, first: _longName);
            await t.tap(find.text('Start Sequence'));
            await t.pump(const Duration(seconds: 1));
          },
          (_) {
            expect(find.text(_longName), findsOneWidget);
            expect(find.text('Stop'), findsOneWidget);
            expect(find.text('Start Sequence'), findsNothing);
          },
          after: (t) async {
            await t.tap(find.text('Stop'));
            await t.pump(const Duration(seconds: 2));
          },
        );
      });

      testWidgets('stretch keyboard open $tag', (t) async {
        await run(
          t,
          'stretch-keyboard',
          (t) async {
            await addStretches(t);
            t.view.viewInsets = const FakeViewPadding(bottom: 300);
            addTearDown(t.view.resetViewInsets);
            await t.tap(find.byType(TextField));
            await t.pump(const Duration(milliseconds: 300));
          },
          (t) {
            expect(FocusManager.instance.primaryFocus?.hasPrimaryFocus, isTrue);
            final field = t.getRect(find.byType(TextField));
            expect(field.bottom, lessThanOrEqualTo(h - 300));
            expect(find.byIcon(Icons.add_circle).hitTestable(), findsOneWidget);
          },
        );
      });
    }
  });

  group('Tools stretch start visibility', () {
    Future<AppDatabase> open(WidgetTester t) async {
      final db = await seededDb(t);
      await pumpScreen(
        t,
        const ToolsScreen(),
        db: db,
        size: const Size(360, 640),
        shell: true,
      );
      await t.tap(find.text('Stretch Timer'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Stretch 0');
      await t.tap(find.byIcon(Icons.add_circle));
      await t.pump();
      return db;
    }

    Future<void> close(WidgetTester t, AppDatabase db) async {
      await t.pumpWidget(const SizedBox());
      await t.runAsync(db.close);
    }

    testWidgets('hidden while keyboard inset is up, back after', (t) async {
      final db = await open(t);
      addTearDown(t.view.resetViewInsets);
      await t.tap(find.byType(TextField));
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Start Sequence'), findsNothing);
      // Keyboard dismissed (e.g. Android back) but focus is still in place.
      t.view.viewInsets = FakeViewPadding.zero;
      await t.pump(const Duration(milliseconds: 300));
      expect(FocusManager.instance.primaryFocus?.hasPrimaryFocus, isTrue);
      expect(find.text('Start Sequence').hitTestable(), findsOneWidget);
      await close(t, db);
    });

    testWidgets('submitting an empty field unfocuses it', (t) async {
      final db = await open(t);
      await t.tap(find.byType(TextField));
      await t.pump();
      expect(
        t.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
        isTrue,
      );
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump();
      expect(
        t.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
        isFalse,
      );
      await close(t, db);
    });
  });
}
