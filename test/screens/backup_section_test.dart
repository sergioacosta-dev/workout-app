import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_app/data/backup.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/theme_provider.dart';
import 'package:workout_app/screens/settings/settings_screen.dart';
import 'package:workout_app/services/backup_files.dart';
import 'package:workout_app/theme/app_look.dart';
import 'package:workout_app/theme/app_theme.dart';

class _Files implements BackupFiles {
  Uint8List? saved;
  Uint8List? toPick;
  bool fail = false;

  @override
  Future<bool> save(String name, Uint8List bytes) async {
    if (fail) throw StateError('disk full');
    saved = bytes;
    return true;
  }

  @override
  Future<Uint8List?> pick() async => toPick;
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late AppDatabase db;
  late _Files files;

  Future<ProviderContainer> pump(WidgetTester t) async {
    t.view.physicalSize = const Size(360, 1200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    files = _Files();
    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      backupFilesProvider.overrideWithValue(files),
      themeSaverProvider.overrideWithValue((_) async {}),
    ]);
    addTearDown(container.dispose);
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => const SettingsScreen()),
    ]);
    await t.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: AppTheme.of(AppThemeId.hazard),
        routerConfig: router,
      ),
    ));
    await t.pumpAndSettle();
    return container;
  }

  Future<void> addPlace(String name) => db.into(db.placesTable).insert(
        PlacesTableCompanion.insert(name: name, equipment: '{}'),
      );
  Future<List<String>> places() async =>
      [for (final p in await db.select(db.placesTable).get()) p.name];

  Future<void> tap(WidgetTester t, String label) async {
    await t.tap(find.text(label));
    await t.pumpAndSettle();
  }

  /// A backup taken while the only place was "Gym", then the device moves on.
  Future<void> gymBackupThenHome() async {
    await addPlace('Gym');
    files.toPick = utf8.encode(await exportBackup(db, theme: 'blush'));
    await db.delete(db.placesTable).go();
    await addPlace('Home');
  }

  testWidgets('back up saves a readable file and shows the date', (t) async {
    await pump(t);
    await addPlace('Gym');
    expect(find.textContaining('Last backup'), findsNothing);

    await tap(t, 'Back up to a file');

    final backup = parseBackup(db, utf8.decode(files.saved!));
    expect(backup.theme, 'hazard');
    expect(find.textContaining('Last backup'), findsOneWidget);
  });

  // Safari only opens the share sheet straight from a tap, so nothing may be
  // awaited between the tap and the save.
  testWidgets('the file is ready before the tap', (t) async {
    final c = await pump(t);
    await c.read(themeIdProvider.notifier).set(AppThemeId.blush);
    await t.pumpAndSettle();

    await t.tap(find.text('Back up to a file'));

    expect(files.saved, isNotNull);
    expect(parseBackup(db, utf8.decode(files.saved!)).theme, 'blush');
    await t.pumpAndSettle();
  });

  testWidgets('a failed save says so and records no date', (t) async {
    await pump(t);
    files.fail = true;
    await tap(t, 'Back up to a file');
    expect(find.text('Could not save the backup.'), findsOneWidget);
    expect(find.textContaining('Last backup'), findsNothing);
  });

  testWidgets('restore asks first, then replaces data and theme', (t) async {
    final c = await pump(t);
    await gymBackupThenHome();

    await tap(t, 'Restore from a file');
    expect(await places(), ['Home'], reason: 'nothing before the confirm');
    await tap(t, 'Replace');

    expect(await places(), ['Gym']);
    expect(c.read(themeIdProvider), AppThemeId.blush);
    expect(find.text('Backup restored.'), findsOneWidget);
  });

  testWidgets('cancel keeps the device as it was', (t) async {
    await pump(t);
    await gymBackupThenHome();
    await tap(t, 'Restore from a file');
    await tap(t, 'Cancel');
    expect(await places(), ['Home']);
  });

  testWidgets('a wrong file is explained and changes nothing', (t) async {
    await pump(t);
    await addPlace('Home');
    files.toPick = utf8.encode('holiday photos');
    await tap(t, 'Restore from a file');
    expect(
      find.text('That file is not a backup from this app.'),
      findsOneWidget,
    );
    expect(await places(), ['Home']);
  });
}
