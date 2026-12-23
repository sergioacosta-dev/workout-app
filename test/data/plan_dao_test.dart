import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/plan_lives.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';

void main() {
  late AppDatabase db;
  late int exercise;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    exercise = (await db.exerciseDao.getAllExercises()).first.id;
  });
  tearDown(() => db.close());

  Future<int> routine(int run, int step) => db.routineDao.createRoutine(
    name: 'Day ${step + 1}',
    description: '',
    style: 'mixed',
    goal: '',
    level: 'beginner',
    equipment: 'None',
    estimatedMinutes: 15,
    source: 'plan',
    planRunId: run,
    planStep: step,
  );

  Future<int> doSet(int routineId) async {
    final session = await db.sessionDao.startSession(routineId);
    await db.sessionDao.logSet(
      sessionId: session,
      exerciseId: exercise,
      setNumber: 1,
      reps: 5,
    );
    return session;
  }

  test('no run is active at first', () async {
    expect(await db.planDao.activeRun(), isNull);
  });

  test('starting a second plan ends the first', () async {
    final first = await db.planDao.startRun('fat_burn');
    final second = await db.planDao.startRun('kickstart');
    expect((await db.planDao.activeRun())!.id, second);
    final all = await db.select(db.planRunsTable).get();
    expect(all.firstWhere((r) => r.id == first).endedAt, isNotNull);
  });

  test('only completed workouts of this run count', () async {
    final old = await db.planDao.startRun('fat_burn');
    await db.sessionDao.completeSession(await doSet(await routine(old, 0)));
    final run = await db.planDao.startRun('fat_burn');
    await db.sessionDao.completeSession(await doSet(await routine(run, 1)));
    await doSet(await routine(run, 2)); // still in progress

    expect((await db.planDao.finishedSteps(run)).keys, [1]);
  });

  test('quitting with no sets does not tick the day, and the saved workout '
      'is found again', () async {
    final run = await db.planDao.startRun('kickstart');
    final id = await routine(run, 0);
    await db.sessionDao.finishEarly(await db.sessionDao.startSession(id));

    expect(await db.planDao.finishedSteps(run), isEmpty);
    expect((await db.planDao.routineForStep(run, 0))!.id, id);
    // A ritual day is found again from any place.
    expect(
      (await db.planDao.routineForStep(run, 0, placeId: 99, anyPlace: true))!.id,
      id,
    );
    expect(await db.planDao.routineForStep(run, 1), isNull);
  });

  test('quitting partway ticks the day', () async {
    final run = await db.planDao.startRun('kickstart');
    await db.sessionDao.finishEarly(await doSet(await routine(run, 0)));
    expect((await db.planDao.finishedSteps(run)).keys, [0]);
  });

  test('a run has the mode it was started with, casual by default', () async {
    await db.planDao.startRun('kickstart');
    expect((await db.planDao.activeRun())!.mode, 'casual');
    await db.planDao.startRun('kickstart', mode: PlanMode.hardcore);
    expect((await db.planDao.activeRun())!.mode, 'hardcore');
  });

  test('every completion of a step is kept, oldest first', () async {
    final run = await db.planDao.startRun('kickstart');
    final id = await routine(run, 0);
    final first = await db.sessionDao.startSession(id);
    await db.sessionDao.completeSession(first);
    final second = await db.sessionDao.startSession(id);
    await db.sessionDao.completeSession(second);

    final all = (await db.planDao.completions(run))[0]!;
    expect(all, hasLength(2));
    expect(all.first.isAfter(all.last), isFalse);
    expect((await db.planDao.finishedSteps(run))[0], all.first);
  });

  test('ending a run keeps its workouts', () async {
    final run = await db.planDao.startRun('kickstart');
    await db.sessionDao.completeSession(await doSet(await routine(run, 0)));
    await db.planDao.endRun(run);

    expect(await db.planDao.activeRun(), isNull);
    expect(await db.sessionDao.getCompletedSessions(), hasLength(1));
    expect(await db.routineDao.getAllRoutines(), hasLength(1));
  });
}
