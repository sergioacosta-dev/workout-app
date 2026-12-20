import 'dart:convert';

import 'package:drift/drift.dart';

import 'database.dart';
import 'seed/preset_exercises.dart';

/// The whole database as one JSON file, and back again. It walks
/// [AppDatabase.allTables], so a new table or column is included by itself.

const _format = 'workout-backup';
const _version = 1;
const kMaxBackupBytes = 20 * 1024 * 1024;

/// A file that cannot be restored; [message] is shown to the user.
class BackupException implements Exception {
  const BackupException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// A file that has been read and checked, not yet applied.
class Backup {
  const Backup._(this._tables, this.theme, this.savedAt);

  final Map<String, List<Map<String, Object?>>> _tables;
  final String? theme;
  final DateTime? savedAt;

  int get finishedWorkouts => _tables['workout_sessions']!
      .where((r) => r['completed_at'] != null)
      .length;
}

Future<String> exportBackup(
  AppDatabase db, {
  required String theme,
  DateTime? now,
}) => db.transaction(() async {
  final tables = <String, Object>{};
  for (final t in db.allTables) {
    final rows = await db
        .customSelect('SELECT * FROM "${t.actualTableName}" ORDER BY rowid')
        .get();
    tables[t.actualTableName] = [
      for (final row in rows)
        {
          // JSON has no NaN or Infinity, and jsonEncode throws on them.
          for (final e in row.data.entries)
            e.key: e.value is double && !(e.value as double).isFinite
                ? null
                : e.value,
        },
    ];
  }
  return jsonEncode({
    'format': _format,
    'version': _version,
    'schema': db.schemaVersion,
    'savedAt': (now ?? DateTime.now()).toIso8601String(),
    'theme': theme,
    'tables': tables,
  });
});

/// Checks everything that can be checked without writing. The file may have
/// been edited or damaged, so nothing in it is trusted.
Backup parseBackup(AppDatabase db, String source) {
  const notOurs = BackupException('That file is not a backup from this app.');
  const damaged = BackupException('That backup file is damaged.');
  if (source.length > kMaxBackupBytes) throw notOurs;
  final Object? root;
  try {
    root = jsonDecode(source);
  } on FormatException {
    throw notOurs;
  }
  if (root is! Map || root['format'] != _format) throw notOurs;
  final schema = root['schema'];
  if (root['version'] != _version ||
      schema is! int ||
      schema < 1 ||
      schema > db.schemaVersion) {
    throw const BackupException(
      'That backup is from a different version of the app. Update the app '
      'on both devices, then back up again.',
    );
  }
  // A backup from an older schema may predate tables and columns. Those are
  // filled from the column's own default; renames and removals are not covered.
  final older = schema < db.schemaVersion;
  final data = root['tables'];
  final names = {for (final t in db.allTables) t.actualTableName};
  if (data is! Map ||
      !data.keys.every(names.contains) ||
      (!older && data.length != names.length)) {
    throw damaged;
  }

  final tables = <String, List<Map<String, Object?>>>{};
  for (final t in db.allTables) {
    final rows = data[t.actualTableName] ?? (older ? const [] : null);
    if (rows is! List) throw damaged;
    final columns = {for (final c in t.$columns) c.$name: c};
    tables[t.actualTableName] = [
      for (final row in rows)
        if (row is Map &&
            row.keys.every(columns.containsKey) &&
            columns.values.every(
              (c) => row.containsKey(c.$name)
                  ? _fits(c, row[c.$name])
                  : older && (c.$nullable || c.defaultValue != null),
            ))
          row.cast<String, Object?>()
        else
          throw damaged,
    ];
  }
  final theme = root['theme'];
  final savedAt = root['savedAt'];
  return Backup._(
    tables,
    theme is String ? theme : null,
    savedAt is String ? DateTime.tryParse(savedAt) : null,
  );
}

/// Whether [v] is a stored (raw SQLite) value that column [c] can hold.
bool _fits(GeneratedColumn c, Object? v) {
  if (v == null) return c.$nullable;
  return switch (c.driftSqlType) {
    DriftSqlType.bool => v == 0 || v == 1,
    DriftSqlType.int || DriftSqlType.dateTime => v is int,
    DriftSqlType.double => v is num && v.isFinite,
    DriftSqlType.string => v is String,
    _ => false,
  };
}

/// Replaces everything in [db] with [backup], all or nothing.
Future<void> restoreBackup(AppDatabase db, Backup backup) async {
  try {
    await db.transaction(() async {
      // Links are checked at the end, so the order of tables does not matter.
      await db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final t in db.allTables) {
        await db.customStatement('DELETE FROM "${t.actualTableName}"');
      }
      for (final t in db.allTables) {
        for (final row in backup._tables[t.actualTableName]!) {
          // Column names were checked against the schema by parseBackup.
          await db.customStatement(
            'INSERT INTO "${t.actualTableName}" '
            '(${row.keys.map((k) => '"$k"').join(', ')}) '
            'VALUES (${List.filled(row.length, '?').join(', ')})',
            row.values.toList(),
          );
        }
      }
      final broken = await db.customSelect('PRAGMA foreign_key_check').get();
      if (broken.isNotEmpty) throw const FormatException('broken links');
      db.markTablesUpdated(db.allTables);
    });
  } catch (e) {
    throw BackupException('Could not restore. Nothing was changed. ($e)');
  }
  // What every launch does: a backup from an older build gets the new presets.
  await seedExercises(db);
  await db.placeDao.cleanEquipmentNames();
}
