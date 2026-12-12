import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:workout_app/data/database.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  // A browser can run cached older code against a newer database. Rewinding
  // the stored version would make the next update fail on every launch.
  test('older code refuses a newer database and leaves its version', () async {
    final sqlite = raw.sqlite3.openInMemory();
    addTearDown(sqlite.dispose);
    final db = AppDatabase.forTesting(
      NativeDatabase.opened(sqlite, closeUnderlyingOnClose: false),
    );
    final newer = db.schemaVersion + 1;
    sqlite.execute('PRAGMA user_version = $newer');

    await expectLater(db.exerciseDao.getAllExercises(), throwsA(anything));
    expect(sqlite.select('PRAGMA user_version').first.values.first, newer);
    await db.close();
  });
}
