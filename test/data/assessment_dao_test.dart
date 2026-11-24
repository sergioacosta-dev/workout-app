import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';

void main() {
  late AppDatabase db;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('empty table: no settled row and an empty run', () async {
    expect(await db.assessmentDao.latestSettled(), isNull);
    expect(await db.assessmentDao.currentRun(), isEmpty);
  });

  test('latestSettled ignores unsettled attempts and returns the newest', () async {
    final dao = db.assessmentDao;
    await dao.insertAttempt(level: 1, rating: 1, settled: false);
    expect(await dao.latestSettled(), isNull);
    await dao.insertAttempt(level: 2, rating: 3, settled: true);
    await dao.insertAttempt(level: 3, rating: 5, settled: false);
    await dao.insertAttempt(level: 2, rating: 2, settled: true);
    final latest = await dao.latestSettled();
    expect(latest!.level, 2);
    expect(latest.rating, 2);
  });

  test('currentRun holds only the attempts after the latest settled row',
      () async {
    final dao = db.assessmentDao;
    await dao.insertAttempt(level: 1, rating: 1, settled: false);
    await dao.insertAttempt(level: 2, rating: 3, settled: true);
    expect(await dao.currentRun(), isEmpty);
    await dao.insertAttempt(level: 2, rating: 1, settled: false);
    await dao.insertAttempt(level: 3, rating: 4, settled: false);
    final run = await dao.currentRun();
    expect(run.map((r) => r.level), [2, 3]);
  });

  test('with no settled row the whole history is the current run', () async {
    final dao = db.assessmentDao;
    await dao.insertAttempt(level: 1, rating: 1, settled: false);
    await dao.insertAttempt(level: 2, rating: 4, settled: false);
    expect((await dao.currentRun()).map((r) => r.level), [1, 2]);
  });
}
