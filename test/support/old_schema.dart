import 'package:workout_app/data/database.dart';

/// Reshapes a current database into a v6 one: plan runs have no mode.
Future<void> downgradeToV6(AppDatabase db) async {
  await db.customStatement('ALTER TABLE plan_runs DROP COLUMN mode');
  await db.customStatement('PRAGMA user_version = 6');
}

/// Reshapes a current database into a v5 one: no plans.
Future<void> downgradeToV5(AppDatabase db) async {
  await db.customStatement('ALTER TABLE routines DROP COLUMN plan_run_id');
  await db.customStatement('ALTER TABLE routines DROP COLUMN plan_step');
  await db.customStatement('DROP TABLE plan_runs');
  await db.customStatement('PRAGMA user_version = 5');
}

/// Reshapes a current database into a v4 one: no `places` table and no
/// `routines.place_id`. SQLite cannot DROP COLUMN a foreign-key column, so
/// `routines` is rebuilt from its own SQL without that column.
Future<void> downgradeToV4(AppDatabase db) async {
  await downgradeToV5(db);
  Future<void> run(String sql) => db.customStatement(sql);
  final row = await db
      .customSelect("SELECT sql FROM sqlite_master WHERE name = 'routines'")
      .getSingle();
  final create = row.read<String>('sql');
  final v4 = create
      .replaceFirst(RegExp(r',\s*"place_id"[^,]*?(?=,|\)$)'), '')
      .replaceFirst('"routines"', '"routines_v4"');
  if (v4.contains('place_id')) throw StateError('place_id not removed: $v4');

  final columns = [
    for (final c in await db.customSelect('PRAGMA table_info(routines)').get())
      if (c.read<String>('name') != 'place_id') '"${c.read<String>('name')}"',
  ].join(', ');

  await run('PRAGMA foreign_keys = OFF');
  await run(v4);
  await run('INSERT INTO routines_v4 ($columns) SELECT $columns FROM routines');
  await run('DROP TABLE routines');
  await run('ALTER TABLE routines_v4 RENAME TO routines');
  await run('DROP TABLE places');
  await run('PRAGMA user_version = 4');
}
