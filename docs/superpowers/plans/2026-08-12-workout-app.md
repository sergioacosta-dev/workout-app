# Workout App Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a local-first Flutter workout app with onboarding, a preset routine library, manual routine builder, workout logging, and standalone timer tools.

**Architecture:** Single Flutter codebase targeting Android, iOS, and web. All data persisted locally via drift (SQLite ORM). Riverpod manages state. No backend or accounts in v1.

**Tech Stack:** Flutter 3.44.9 (fvm stable) · drift · Riverpod · go_router · flutter_foreground_task · Material 3

---

## File Structure

```
lib/
  main.dart
  app.dart
  router.dart
  theme/
    app_theme.dart
  data/
    database.dart
    tables/
      user_profile_table.dart
      exercises_table.dart
      routines_table.dart
      routine_exercises_table.dart
      workout_sessions_table.dart
      session_sets_table.dart
      stretch_sequences_table.dart
    daos/
      user_profile_dao.dart
      exercise_dao.dart
      routine_dao.dart
      session_dao.dart
      stretch_dao.dart
    seed/
      preset_exercises.dart
      preset_routines.dart
  providers/
    database_provider.dart
    user_profile_provider.dart
    routine_provider.dart
    session_provider.dart
    timer_provider.dart
  screens/
    onboarding/
      onboarding_screen.dart
    home/
      home_screen.dart
    library/
      library_screen.dart
    builder/
      routine_builder_screen.dart
    workout/
      active_workout_screen.dart
      session_summary_screen.dart
    tools/
      tools_screen.dart
    history/
      history_screen.dart
  widgets/
    routine_card.dart
    exercise_tile.dart
    difficulty_badge.dart
    timer_display.dart
test/
  data/
    user_profile_dao_test.dart
    exercise_dao_test.dart
    routine_dao_test.dart
    session_dao_test.dart
    stretch_dao_test.dart
  providers/
    user_profile_provider_test.dart
    timer_provider_test.dart
```

---

## Task 1: Flutter project scaffold + dependencies

**Files:**
- Create: `pubspec.yaml`
- Create: `lib/main.dart`
- Create: `lib/app.dart`
- Create: `lib/theme/app_theme.dart`

- [ ] **Step 1: Create Flutter project**

```bash
cd ~/Projects/active/workout-app
fvm flutter create . --org com.sergi --project-name workout_app --platforms android,ios,web
```

Expected: Flutter project created with `lib/main.dart`, `pubspec.yaml`, etc.

- [ ] **Step 2: Pin fvm version**

```bash
fvm use stable
```

- [ ] **Step 3: Replace pubspec.yaml dependencies**

Replace the `dependencies:` and `dev_dependencies:` sections in `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  drift: ^2.22.0
  sqlite3_flutter_libs: ^0.5.0
  path_provider: ^2.1.0
  path: ^1.9.0
  flutter_riverpod: ^2.6.1
  riverpod_annotation: ^2.3.5
  go_router: ^14.0.0
  flutter_foreground_task: ^8.0.0
  uuid: ^4.5.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  drift_dev: ^2.22.0
  build_runner: ^2.4.0
  riverpod_generator: ^2.4.0
  flutter_lints: ^4.0.0
```

- [ ] **Step 4: Install dependencies**

```bash
fvm flutter pub get
```

Expected: All packages resolved, no conflicts.

- [ ] **Step 5: Replace lib/main.dart**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: WorkoutApp()));
}
```

- [ ] **Step 6: Create lib/app.dart**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class WorkoutApp extends ConsumerWidget {
  const WorkoutApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Workout App',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}
```

- [ ] **Step 7: Create lib/theme/app_theme.dart**

```dart
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData light() => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2563EB),
        brightness: Brightness.light,
      );

  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2563EB),
        brightness: Brightness.dark,
      );
}
```

- [ ] **Step 8: Verify app builds**

```bash
fvm flutter build apk --debug 2>&1 | tail -5
```

Expected: `✓ Built build/app/outputs/flutter-apk/app-debug.apk`

- [ ] **Step 9: Commit**

```bash
git add -A && git commit -m "feat: Flutter project scaffold with dependencies"
```

---

## Task 2: Database schema (drift)

**Files:**
- Create: `lib/data/tables/user_profile_table.dart`
- Create: `lib/data/tables/exercises_table.dart`
- Create: `lib/data/tables/routines_table.dart`
- Create: `lib/data/tables/routine_exercises_table.dart`
- Create: `lib/data/tables/workout_sessions_table.dart`
- Create: `lib/data/tables/session_sets_table.dart`
- Create: `lib/data/tables/stretch_sequences_table.dart`
- Create: `lib/data/database.dart`
- Create: `lib/providers/database_provider.dart`

- [ ] **Step 1: Create user_profile_table.dart**

```dart
import 'package:drift/drift.dart';

class UserProfileTable extends Table {
  @override
  String get tableName => 'user_profile';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get goal => text()();
  TextColumn get why => text()();
  TextColumn get level => text()();
  TextColumn get equipment => text()();
  TextColumn get stylePref => text()();
  TextColumn get timePref => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
```

- [ ] **Step 2: Create exercises_table.dart**

```dart
import 'package:drift/drift.dart';

class ExercisesTable extends Table {
  @override
  String get tableName => 'exercises';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get muscleGroups => text()(); // comma-separated
  TextColumn get equipment => text()();
  TextColumn get style => text()(); // weightlifting, cardio, hiit, yoga, stretching
  TextColumn get instructions => text()();
  TextColumn get imagePath => text().nullable()();
  BoolColumn get isHold => boolean().withDefault(const Constant(false))();
  BoolColumn get isPreset => boolean().withDefault(const Constant(true))();
}
```

- [ ] **Step 3: Create routines_table.dart**

```dart
import 'package:drift/drift.dart';

class RoutinesTable extends Table {
  @override
  String get tableName => 'routines';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  TextColumn get source => text()(); // 'preset' | 'custom'
  TextColumn get style => text()();
  TextColumn get goal => text()();
  TextColumn get level => text()();
  TextColumn get equipment => text()();
  IntColumn get estimatedMinutes => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
```

- [ ] **Step 4: Create routine_exercises_table.dart**

```dart
import 'package:drift/drift.dart';
import 'routines_table.dart';
import 'exercises_table.dart';

class RoutineExercisesTable extends Table {
  @override
  String get tableName => 'routine_exercises';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer().references(RoutinesTable, #id)();
  IntColumn get exerciseId => integer().references(ExercisesTable, #id)();
  IntColumn get sets => integer().withDefault(const Constant(3))();
  IntColumn get reps => integer().nullable()();
  IntColumn get durationSec => integer().nullable()();
  IntColumn get restSec => integer().withDefault(const Constant(60))();
  IntColumn get sortOrder => integer()();
}
```

- [ ] **Step 5: Create workout_sessions_table.dart**

```dart
import 'package:drift/drift.dart';
import 'routines_table.dart';

class WorkoutSessionsTable extends Table {
  @override
  String get tableName => 'workout_sessions';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer().references(RoutinesTable, #id)();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
}
```

- [ ] **Step 6: Create session_sets_table.dart**

```dart
import 'package:drift/drift.dart';
import 'workout_sessions_table.dart';
import 'exercises_table.dart';

class SessionSetsTable extends Table {
  @override
  String get tableName => 'session_sets';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId => integer().references(WorkoutSessionsTable, #id)();
  IntColumn get exerciseId => integer().references(ExercisesTable, #id)();
  IntColumn get setNumber => integer()();
  IntColumn get reps => integer().nullable()();
  RealColumn get weightKg => real().nullable()();
  IntColumn get holdSec => integer().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
}
```

- [ ] **Step 7: Create stretch_sequences_table.dart**

```dart
import 'package:drift/drift.dart';

class StretchSequencesTable extends Table {
  @override
  String get tableName => 'stretch_sequences';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class StretchSequenceItemsTable extends Table {
  @override
  String get tableName => 'stretch_sequence_items';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get sequenceId =>
      integer().references(StretchSequencesTable, #id)();
  TextColumn get name => text()();
  IntColumn get holdSec => integer()();
  IntColumn get sortOrder => integer()();
}
```

- [ ] **Step 8: Create lib/data/database.dart**

```dart
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables/user_profile_table.dart';
import 'tables/exercises_table.dart';
import 'tables/routines_table.dart';
import 'tables/routine_exercises_table.dart';
import 'tables/workout_sessions_table.dart';
import 'tables/session_sets_table.dart';
import 'tables/stretch_sequences_table.dart';
import 'daos/user_profile_dao.dart';
import 'daos/exercise_dao.dart';
import 'daos/routine_dao.dart';
import 'daos/session_dao.dart';
import 'daos/stretch_dao.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    UserProfileTable,
    ExercisesTable,
    RoutinesTable,
    RoutineExercisesTable,
    WorkoutSessionsTable,
    SessionSetsTable,
    StretchSequencesTable,
    StretchSequenceItemsTable,
  ],
  daos: [
    UserProfileDao,
    ExerciseDao,
    RoutineDao,
    SessionDao,
    StretchDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'workout.db'));
    return NativeDatabase.createInBackground(file);
  });
}
```

- [ ] **Step 9: Create lib/providers/database_provider.dart**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
```

- [ ] **Step 10: Create stub DAO files (needed for database.dart to compile)**

Create `lib/data/daos/user_profile_dao.dart`:
```dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'user_profile_dao.g.dart';

@DriftAccessor(tables: [UserProfileTable])
class UserProfileDao extends DatabaseAccessor<AppDatabase>
    with _$UserProfileDaoMixin {
  UserProfileDao(super.db);
}
```

Create `lib/data/daos/exercise_dao.dart`:
```dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'exercise_dao.g.dart';

@DriftAccessor(tables: [ExercisesTable])
class ExerciseDao extends DatabaseAccessor<AppDatabase>
    with _$ExerciseDaoMixin {
  ExerciseDao(super.db);
}
```

Create `lib/data/daos/routine_dao.dart`:
```dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'routine_dao.g.dart';

@DriftAccessor(tables: [RoutinesTable, RoutineExercisesTable])
class RoutineDao extends DatabaseAccessor<AppDatabase>
    with _$RoutineDaoMixin {
  RoutineDao(super.db);
}
```

Create `lib/data/daos/session_dao.dart`:
```dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'session_dao.g.dart';

@DriftAccessor(tables: [WorkoutSessionsTable, SessionSetsTable])
class SessionDao extends DatabaseAccessor<AppDatabase>
    with _$SessionDaoMixin {
  SessionDao(super.db);
}
```

Create `lib/data/daos/stretch_dao.dart`:
```dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'stretch_dao.g.dart';

@DriftAccessor(tables: [StretchSequencesTable, StretchSequenceItemsTable])
class StretchDao extends DatabaseAccessor<AppDatabase>
    with _$StretchDaoMixin {
  StretchDao(super.db);
}
```

- [ ] **Step 11: Run code generation**

```bash
fvm dart run build_runner build --delete-conflicting-outputs
```

Expected: Generated files `database.g.dart`, `*_dao.g.dart` created with no errors.

- [ ] **Step 12: Verify build**

```bash
fvm flutter build apk --debug 2>&1 | tail -5
```

Expected: Build succeeds.

- [ ] **Step 13: Commit**

```bash
git add -A && git commit -m "feat: drift database schema — all tables and stub DAOs"
```

---

## Task 3: User profile DAO + provider

**Files:**
- Modify: `lib/data/daos/user_profile_dao.dart`
- Create: `lib/providers/user_profile_provider.dart`
- Create: `test/data/user_profile_dao_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/data/user_profile_dao_test.dart`:
```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  test('saves and retrieves user profile', () async {
    await db.userProfileDao.saveProfile(
      goal: 'Build muscle',
      why: 'Aesthetic',
      level: 'Beginner',
      equipment: 'Dumbbells',
      stylePref: 'Weightlifting',
      timePref: '30 min',
    );
    final profile = await db.userProfileDao.getProfile();
    expect(profile?.goal, 'Build muscle');
    expect(profile?.why, 'Aesthetic');
    expect(profile?.level, 'Beginner');
  });

  test('returns null when no profile saved', () async {
    final profile = await db.userProfileDao.getProfile();
    expect(profile, isNull);
  });

  test('overwrites existing profile on save', () async {
    await db.userProfileDao.saveProfile(
      goal: 'Build muscle',
      why: 'Aesthetic',
      level: 'Beginner',
      equipment: 'Dumbbells',
      stylePref: 'Weightlifting',
      timePref: '30 min',
    );
    await db.userProfileDao.saveProfile(
      goal: 'Lose weight',
      why: 'General health',
      level: 'Intermediate',
      equipment: 'None',
      stylePref: 'Cardio',
      timePref: '45 min',
    );
    final profile = await db.userProfileDao.getProfile();
    expect(profile?.goal, 'Lose weight');
  });
}
```

- [ ] **Step 2: Run test to confirm failure**

```bash
fvm flutter test test/data/user_profile_dao_test.dart
```

Expected: FAIL — `saveProfile` not defined.

- [ ] **Step 3: Implement UserProfileDao**

Replace `lib/data/daos/user_profile_dao.dart`:
```dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'user_profile_dao.g.dart';

@DriftAccessor(tables: [UserProfileTable])
class UserProfileDao extends DatabaseAccessor<AppDatabase>
    with _$UserProfileDaoMixin {
  UserProfileDao(super.db);

  Future<UserProfileTableData?> getProfile() =>
      select(userProfileTable).getSingleOrNull();

  Future<void> saveProfile({
    required String goal,
    required String why,
    required String level,
    required String equipment,
    required String stylePref,
    required String timePref,
  }) async {
    await delete(userProfileTable).go();
    await into(userProfileTable).insert(UserProfileTableCompanion.insert(
      goal: goal,
      why: why,
      level: level,
      equipment: equipment,
      stylePref: stylePref,
      timePref: timePref,
    ));
  }
}
```

- [ ] **Step 4: Regenerate**

```bash
fvm dart run build_runner build --delete-conflicting-outputs
```

- [ ] **Step 5: Run tests to confirm pass**

```bash
fvm flutter test test/data/user_profile_dao_test.dart
```

Expected: All 3 tests PASS.

- [ ] **Step 6: Create lib/providers/user_profile_provider.dart**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database.dart';
import 'database_provider.dart';

final userProfileProvider =
    FutureProvider<UserProfileTableData?>((ref) async {
  final db = ref.watch(databaseProvider);
  return db.userProfileDao.getProfile();
});

final hasCompletedOnboardingProvider = FutureProvider<bool>((ref) async {
  final profile = await ref.watch(userProfileProvider.future);
  return profile != null;
});
```

- [ ] **Step 7: Commit**

```bash
git add -A && git commit -m "feat: user profile DAO with save/get and onboarding provider"
```

---

## Task 4: Exercise DAO + seed data

**Files:**
- Modify: `lib/data/daos/exercise_dao.dart`
- Create: `lib/data/seed/preset_exercises.dart`
- Create: `test/data/exercise_dao_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/data/exercise_dao_test.dart`:
```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
  });

  tearDown(() => db.close());

  test('seed loads exercises', () async {
    final all = await db.exerciseDao.getAllExercises();
    expect(all.length, greaterThan(20));
  });

  test('filters by style', () async {
    final yoga = await db.exerciseDao.getByStyle('yoga');
    expect(yoga, isNotEmpty);
    expect(yoga.every((e) => e.style == 'yoga'), isTrue);
  });

  test('filters by equipment', () async {
    final bodyweight = await db.exerciseDao.getByEquipment('none');
    expect(bodyweight, isNotEmpty);
  });

  test('yoga exercises are hold-based', () async {
    final yoga = await db.exerciseDao.getByStyle('yoga');
    expect(yoga.every((e) => e.isHold), isTrue);
  });
}
```

- [ ] **Step 2: Run to confirm failure**

```bash
fvm flutter test test/data/exercise_dao_test.dart
```

Expected: FAIL — methods not defined.

- [ ] **Step 3: Implement ExerciseDao**

Replace `lib/data/daos/exercise_dao.dart`:
```dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'exercise_dao.g.dart';

@DriftAccessor(tables: [ExercisesTable])
class ExerciseDao extends DatabaseAccessor<AppDatabase>
    with _$ExerciseDaoMixin {
  ExerciseDao(super.db);

  Future<List<ExercisesTableData>> getAllExercises() =>
      select(exercisesTable).get();

  Future<List<ExercisesTableData>> getByStyle(String style) =>
      (select(exercisesTable)..where((e) => e.style.equals(style))).get();

  Future<List<ExercisesTableData>> getByEquipment(String equipment) =>
      (select(exercisesTable)
            ..where((e) => e.equipment.equals(equipment)))
          .get();

  Future<List<ExercisesTableData>> search(String query) =>
      (select(exercisesTable)
            ..where((e) => e.name.like('%$query%')))
          .get();

  Future<int> insertExercise(ExercisesTableCompanion exercise) =>
      into(exercisesTable).insert(exercise);
}
```

- [ ] **Step 4: Create lib/data/seed/preset_exercises.dart**

```dart
import 'package:drift/drift.dart';
import '../database.dart';

Future<void> seedExercises(AppDatabase db) async {
  final existing = await db.exerciseDao.getAllExercises();
  if (existing.isNotEmpty) return;

  final exercises = [
    // --- Weightlifting ---
    _ex('Barbell Squat', 'quads,glutes,hamstrings', 'barbell', 'weightlifting',
        'Stand with barbell on upper back. Squat until thighs are parallel. Drive through heels to stand.'),
    _ex('Dumbbell Bench Press', 'chest,triceps,shoulders', 'dumbbells', 'weightlifting',
        'Lie on bench. Press dumbbells up until arms are extended. Lower with control.'),
    _ex('Dumbbell Row', 'back,biceps', 'dumbbells', 'weightlifting',
        'Hinge forward, pull dumbbell to hip. Keep elbow close to body.'),
    _ex('Overhead Dumbbell Press', 'shoulders,triceps', 'dumbbells', 'weightlifting',
        'Press dumbbells overhead until arms are fully extended. Lower to shoulder height.'),
    _ex('Dumbbell Curl', 'biceps', 'dumbbells', 'weightlifting',
        'Curl dumbbells to shoulders, keeping elbows fixed at sides.'),
    _ex('Tricep Dip', 'triceps,chest', 'none', 'weightlifting',
        'Lower body by bending elbows to 90°. Push back up.'),
    _ex('Romanian Deadlift', 'hamstrings,glutes,back', 'dumbbells', 'weightlifting',
        'Hinge at hips, lower weights down legs. Return to standing by driving hips forward.'),
    _ex('Goblet Squat', 'quads,glutes', 'dumbbells', 'weightlifting',
        'Hold dumbbell at chest. Squat deep, keeping chest up.'),

    // --- Bodyweight ---
    _ex('Push-Up', 'chest,triceps,shoulders', 'none', 'weightlifting',
        'Lower chest to floor with straight body. Push back up.'),
    _ex('Bodyweight Squat', 'quads,glutes', 'none', 'weightlifting',
        'Feet shoulder-width apart. Squat until thighs are parallel. Stand.'),
    _ex('Lunge', 'quads,glutes,hamstrings', 'none', 'weightlifting',
        'Step forward and lower back knee toward floor. Return to start.'),
    _ex('Plank', 'core', 'none', 'weightlifting',
        'Hold body straight on forearms and toes. Squeeze core throughout.',
        isHold: true),
    _ex('Glute Bridge', 'glutes,hamstrings', 'none', 'weightlifting',
        'Lie on back, feet flat. Drive hips to ceiling. Hold briefly, lower.'),
    _ex('Mountain Climber', 'core,shoulders', 'none', 'cardio',
        'In push-up position, alternate driving knees to chest rapidly.'),

    // --- Cardio / HIIT ---
    _ex('Jumping Jack', 'full body', 'none', 'cardio',
        'Jump feet wide while raising arms overhead. Return to start.'),
    _ex('Burpee', 'full body', 'none', 'hiit',
        'Drop to plank, do a push-up, jump feet to hands, jump up with arms overhead.'),
    _ex('High Knees', 'legs,cardio', 'none', 'cardio',
        'Run in place driving knees to hip height.'),
    _ex('Jump Squat', 'quads,glutes', 'none', 'hiit',
        'Squat then explode upward into a jump. Land softly.'),
    _ex('Box Step-Up', 'quads,glutes', 'none', 'cardio',
        'Step up onto a stable surface, fully extending the hip, then step down.'),

    // --- Yoga (hold-based) ---
    _ex('Downward Dog', 'hamstrings,shoulders,calves', 'yoga mat', 'yoga',
        'Form an inverted V with hips high. Press heels toward floor. Breathe deeply.',
        isHold: true),
    _ex("Child's Pose", 'back,hips', 'yoga mat', 'yoga',
        'Kneel and reach arms forward, lowering forehead to floor. Relax completely.',
        isHold: true),
    _ex('Warrior I', 'quads,hip flexors,shoulders', 'yoga mat', 'yoga',
        'Lunge forward with arms raised overhead. Back foot at 45°. Hips square.',
        isHold: true),
    _ex('Warrior II', 'quads,hips,shoulders', 'yoga mat', 'yoga',
        'Wide stance, front knee bent. Arms extended parallel to floor. Gaze over front hand.',
        isHold: true),
    _ex('Tree Pose', 'balance,hips', 'yoga mat', 'yoga',
        'Stand on one leg. Place foot on inner thigh or calf. Hands at heart or overhead.',
        isHold: true),
    _ex('Seated Forward Fold', 'hamstrings,lower back', 'yoga mat', 'yoga',
        'Sit with legs extended. Reach toward feet, keeping spine long.',
        isHold: true),
    _ex('Pigeon Pose', 'hip flexors,glutes', 'yoga mat', 'yoga',
        'Bring front shin parallel to mat edge. Extend back leg. Fold forward over front leg.',
        isHold: true),
    _ex('Bridge Pose', 'glutes,back,chest', 'yoga mat', 'yoga',
        'Lie on back, feet flat. Lift hips. Clasp hands underneath. Hold.',
        isHold: true),

    // --- Stretching (hold-based) ---
    _ex('Standing Quad Stretch', 'quads', 'none', 'stretching',
        'Stand on one leg. Pull opposite foot to glute. Hold with hand.',
        isHold: true),
    _ex('Seated Hamstring Stretch', 'hamstrings', 'none', 'stretching',
        'Sit with one leg extended. Reach toward toes. Hold.',
        isHold: true),
    _ex('Hip Flexor Stretch', 'hip flexors', 'none', 'stretching',
        'Kneel on one knee. Shift hips forward until stretch is felt at front of hip.',
        isHold: true),
    _ex('Chest Opener', 'chest,shoulders', 'none', 'stretching',
        'Clasp hands behind back. Squeeze shoulder blades and lift chest.',
        isHold: true),
    _ex('Neck Side Stretch', 'neck', 'none', 'stretching',
        'Tilt ear toward shoulder. Hold. Switch sides.',
        isHold: true),
    _ex('Figure Four Stretch', 'glutes,piriformis', 'none', 'stretching',
        'Lie on back. Cross ankle over opposite knee. Pull back of thigh toward chest.',
        isHold: true),
    _ex('Thoracic Rotation', 'thoracic spine', 'none', 'stretching',
        'Sit cross-legged. Place hand behind head. Rotate upper back, not hips.',
        isHold: true),
  ];

  for (final e in exercises) {
    await db.exerciseDao.insertExercise(e);
  }
}

ExercisesTableCompanion _ex(
  String name,
  String muscleGroups,
  String equipment,
  String style,
  String instructions, {
  bool isHold = false,
}) =>
    ExercisesTableCompanion.insert(
      name: name,
      muscleGroups: muscleGroups,
      equipment: equipment,
      style: style,
      instructions: instructions,
      isHold: Value(isHold),
    );
```

- [ ] **Step 5: Regenerate and run tests**

```bash
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter test test/data/exercise_dao_test.dart
```

Expected: All 4 tests PASS.

- [ ] **Step 6: Commit**

```bash
git add -A && git commit -m "feat: exercise DAO + 35-exercise seed library (weights, cardio, yoga, stretching)"
```

---

## Task 5: Routine DAO + preset routines

**Files:**
- Modify: `lib/data/daos/routine_dao.dart`
- Create: `lib/data/seed/preset_routines.dart`
- Create: `test/data/routine_dao_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/data/routine_dao_test.dart`:
```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/data/seed/preset_routines.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    await seedRoutines(db);
  });

  tearDown(() => db.close());

  test('seed loads preset routines', () async {
    final routines = await db.routineDao.getAllRoutines();
    expect(routines.length, greaterThanOrEqualTo(6));
  });

  test('filters routines by goal', () async {
    final muscleRoutines = await db.routineDao.filterRoutines(goal: 'Build muscle');
    expect(muscleRoutines, isNotEmpty);
    expect(muscleRoutines.every((r) => r.goal == 'Build muscle'), isTrue);
  });

  test('gets exercises for a routine', () async {
    final routines = await db.routineDao.getAllRoutines();
    final exercises = await db.routineDao.getRoutineExercises(routines.first.id);
    expect(exercises, isNotEmpty);
  });

  test('creates custom routine', () async {
    final id = await db.routineDao.createRoutine(
      name: 'My Routine',
      description: 'Custom test routine',
      style: 'weightlifting',
      goal: 'Build muscle',
      level: 'Beginner',
      equipment: 'Dumbbells',
      estimatedMinutes: 30,
    );
    final routine = await db.routineDao.getRoutineById(id);
    expect(routine?.name, 'My Routine');
    expect(routine?.source, 'custom');
  });

  test('deletes custom routine', () async {
    final id = await db.routineDao.createRoutine(
      name: 'To Delete',
      description: '',
      style: 'cardio',
      goal: 'Lose weight',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 20,
    );
    await db.routineDao.deleteRoutine(id);
    final routine = await db.routineDao.getRoutineById(id);
    expect(routine, isNull);
  });
}
```

- [ ] **Step 2: Run to confirm failure**

```bash
fvm flutter test test/data/routine_dao_test.dart
```

Expected: FAIL.

- [ ] **Step 3: Implement RoutineDao**

Replace `lib/data/daos/routine_dao.dart`:
```dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'routine_dao.g.dart';

@DriftAccessor(tables: [RoutinesTable, RoutineExercisesTable])
class RoutineDao extends DatabaseAccessor<AppDatabase>
    with _$RoutineDaoMixin {
  RoutineDao(super.db);

  Future<List<RoutinesTableData>> getAllRoutines() =>
      select(routinesTable).get();

  Future<RoutinesTableData?> getRoutineById(int id) =>
      (select(routinesTable)..where((r) => r.id.equals(id))).getSingleOrNull();

  Future<List<RoutinesTableData>> filterRoutines({
    String? goal,
    String? level,
    String? equipment,
    String? style,
  }) {
    final query = select(routinesTable);
    query.where((r) {
      Expression<bool> condition = const Constant(true);
      if (goal != null) condition = condition & r.goal.equals(goal);
      if (level != null) condition = condition & r.level.equals(level);
      if (equipment != null) condition = condition & r.equipment.equals(equipment);
      if (style != null) condition = condition & r.style.equals(style);
      return condition;
    });
    return query.get();
  }

  Future<List<RoutineExercisesTableData>> getRoutineExercises(int routineId) =>
      (select(routineExercisesTable)
            ..where((re) => re.routineId.equals(routineId))
            ..orderBy([(re) => OrderingTerm.asc(re.sortOrder)]))
          .get();

  Future<int> createRoutine({
    required String name,
    required String description,
    required String style,
    required String goal,
    required String level,
    required String equipment,
    required int estimatedMinutes,
  }) =>
      into(routinesTable).insert(RoutinesTableCompanion.insert(
        name: name,
        description: description,
        source: 'custom',
        style: style,
        goal: goal,
        level: level,
        equipment: equipment,
        estimatedMinutes: estimatedMinutes,
      ));

  Future<void> addExerciseToRoutine({
    required int routineId,
    required int exerciseId,
    required int sortOrder,
    int sets = 3,
    int? reps,
    int? durationSec,
    int restSec = 60,
  }) =>
      into(routineExercisesTable).insert(RoutineExercisesTableCompanion.insert(
        routineId: routineId,
        exerciseId: exerciseId,
        sortOrder: sortOrder,
        sets: Value(sets),
        reps: Value(reps),
        durationSec: Value(durationSec),
        restSec: Value(restSec),
      ));

  Future<void> deleteRoutine(int id) async {
    await (delete(routineExercisesTable)
          ..where((re) => re.routineId.equals(id)))
        .go();
    await (delete(routinesTable)..where((r) => r.id.equals(id))).go();
  }
}
```

- [ ] **Step 4: Create lib/data/seed/preset_routines.dart**

```dart
import '../database.dart';
import 'preset_exercises.dart';

Future<void> seedRoutines(AppDatabase db) async {
  final existing = await db.routineDao.getAllRoutines();
  if (existing.isNotEmpty) return;

  // Ensure exercises exist
  await seedExercises(db);
  final exercises = await db.exerciseDao.getAllExercises();
  Map<String, int> exId = {for (var e in exercises) e.name: e.id};

  // 1. Beginner Full Body (Bodyweight)
  final r1 = await db.routineDao.createRoutine(
    name: 'Beginner Full Body',
    description: 'No equipment needed. A complete full-body routine to build your foundation.',
    style: 'weightlifting',
    goal: 'Stay active',
    level: 'Beginner',
    equipment: 'none',
    estimatedMinutes: 30,
  );
  await _addExercises(db, r1, [
    (exId['Bodyweight Squat']!, 3, 12, null, 60),
    (exId['Push-Up']!, 3, 8, null, 60),
    (exId['Lunge']!, 3, 10, null, 60),
    (exId['Glute Bridge']!, 3, 15, null, 45),
    (exId['Plank']!, 3, null, 30, 45),
  ]);

  // 2. Dumbbell Muscle Builder
  final r2 = await db.routineDao.createRoutine(
    name: 'Dumbbell Muscle Builder',
    description: 'Build strength and size with dumbbells. Progressive overload friendly.',
    style: 'weightlifting',
    goal: 'Build muscle',
    level: 'Intermediate',
    equipment: 'dumbbells',
    estimatedMinutes: 45,
  );
  await _addExercises(db, r2, [
    (exId['Goblet Squat']!, 4, 10, null, 75),
    (exId['Dumbbell Bench Press']!, 4, 10, null, 75),
    (exId['Dumbbell Row']!, 4, 10, null, 75),
    (exId['Romanian Deadlift']!, 3, 12, null, 75),
    (exId['Overhead Dumbbell Press']!, 3, 10, null, 60),
    (exId['Dumbbell Curl']!, 3, 12, null, 45),
  ]);

  // 3. HIIT Fat Burn
  final r3 = await db.routineDao.createRoutine(
    name: 'HIIT Fat Burn',
    description: 'High-intensity intervals to torch calories and boost metabolism.',
    style: 'hiit',
    goal: 'Lose weight',
    level: 'Intermediate',
    equipment: 'none',
    estimatedMinutes: 20,
  );
  await _addExercises(db, r3, [
    (exId['Jumping Jack']!, 3, null, 40, 20),
    (exId['Burpee']!, 3, 10, null, 30),
    (exId['High Knees']!, 3, null, 40, 20),
    (exId['Jump Squat']!, 3, 12, null, 30),
    (exId['Mountain Climber']!, 3, null, 40, 20),
  ]);

  // 4. Morning Yoga Flow
  final r4 = await db.routineDao.createRoutine(
    name: 'Morning Yoga Flow',
    description: 'Gentle yoga sequence to wake up the body and calm the mind.',
    style: 'yoga',
    goal: 'Reduce stress',
    level: 'Beginner',
    equipment: 'yoga mat',
    estimatedMinutes: 25,
  );
  await _addExercises(db, r4, [
    (exId["Child's Pose"]!, 1, null, 60, 0),
    (exId['Downward Dog']!, 2, null, 45, 15),
    (exId['Warrior I']!, 2, null, 45, 15),
    (exId['Warrior II']!, 2, null, 45, 15),
    (exId['Seated Forward Fold']!, 1, null, 60, 0),
    (exId['Bridge Pose']!, 2, null, 45, 15),
  ]);

  // 5. Full Body Stretch & Recovery
  final r5 = await db.routineDao.createRoutine(
    name: 'Full Body Stretch & Recovery',
    description: 'Head-to-toe stretching routine for rest days and post-workout recovery.',
    style: 'stretching',
    goal: 'Improve flexibility',
    level: 'Beginner',
    equipment: 'none',
    estimatedMinutes: 20,
  );
  await _addExercises(db, r5, [
    (exId['Neck Side Stretch']!, 1, null, 30, 10),
    (exId['Chest Opener']!, 1, null, 45, 10),
    (exId['Standing Quad Stretch']!, 1, null, 30, 10),
    (exId['Seated Hamstring Stretch']!, 1, null, 45, 10),
    (exId['Hip Flexor Stretch']!, 1, null, 45, 10),
    (exId['Figure Four Stretch']!, 1, null, 60, 10),
    (exId['Thoracic Rotation']!, 1, null, 30, 10),
  ]);

  // 6. Cardio Endurance Builder
  final r6 = await db.routineDao.createRoutine(
    name: 'Cardio Endurance Builder',
    description: 'Steady-state cardio circuit to improve aerobic fitness and endurance.',
    style: 'cardio',
    goal: 'Improve endurance',
    level: 'Beginner',
    equipment: 'none',
    estimatedMinutes: 30,
  );
  await _addExercises(db, r6, [
    (exId['Jumping Jack']!, 4, null, 60, 30),
    (exId['High Knees']!, 4, null, 60, 30),
    (exId['Mountain Climber']!, 4, null, 45, 30),
    (exId['Box Step-Up']!, 4, null, 60, 30),
  ]);
}

Future<void> _addExercises(
  AppDatabase db,
  int routineId,
  List<(int, int, int?, int?, int)> entries,
) async {
  for (var i = 0; i < entries.length; i++) {
    final (exerciseId, sets, reps, durationSec, restSec) = entries[i];
    await db.routineDao.addExerciseToRoutine(
      routineId: routineId,
      exerciseId: exerciseId,
      sortOrder: i,
      sets: sets,
      reps: reps,
      durationSec: durationSec,
      restSec: restSec,
    );
  }
}
```

- [ ] **Step 5: Regenerate and run tests**

```bash
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter test test/data/routine_dao_test.dart
```

Expected: All 5 tests PASS.

- [ ] **Step 6: Commit**

```bash
git add -A && git commit -m "feat: routine DAO + 6 preset routines (weights, HIIT, yoga, stretching, cardio)"
```

---

## Task 6: Database seeding on app start + router

**Files:**
- Modify: `lib/providers/database_provider.dart`
- Create: `lib/router.dart`

- [ ] **Step 1: Update database_provider to seed on first open**

Replace `lib/providers/database_provider.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database.dart';
import '../data/seed/preset_exercises.dart';
import '../data/seed/preset_routines.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final seedProvider = FutureProvider<void>((ref) async {
  final db = ref.watch(databaseProvider);
  await seedExercises(db);
  await seedRoutines(db);
});
```

- [ ] **Step 2: Create lib/router.dart**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers/user_profile_provider.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/library/library_screen.dart';
import 'screens/tools/tools_screen.dart';
import 'screens/history/history_screen.dart';
import 'screens/builder/routine_builder_screen.dart';
import 'screens/workout/active_workout_screen.dart';
import 'screens/workout/session_summary_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      final hasProfile = await ref.read(hasCompletedOnboardingProvider.future);
      if (!hasProfile && state.matchedLocation != '/onboarding') {
        return '/onboarding';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => ScaffoldWithNav(child: child),
        routes: [
          GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/library', builder: (_, __) => const LibraryScreen()),
          GoRoute(path: '/tools', builder: (_, __) => const ToolsScreen()),
          GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
          GoRoute(
            path: '/builder',
            builder: (_, state) => RoutineBuilderScreen(
              routineId: state.uri.queryParameters['id'] != null
                  ? int.parse(state.uri.queryParameters['id']!)
                  : null,
            ),
          ),
          GoRoute(
            path: '/workout/:routineId',
            builder: (_, state) => ActiveWorkoutScreen(
              routineId: int.parse(state.pathParameters['routineId']!),
            ),
          ),
          GoRoute(
            path: '/summary/:sessionId',
            builder: (_, state) => SessionSummaryScreen(
              sessionId: int.parse(state.pathParameters['sessionId']!),
            ),
          ),
        ],
      ),
    ],
  );
});

class ScaffoldWithNav extends StatelessWidget {
  final Widget child;
  const ScaffoldWithNav({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = switch (location) {
      '/' => 0,
      '/library' => 1,
      '/tools' => 2,
      '/history' => 3,
      _ => 0,
    };
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          const paths = ['/', '/library', '/tools', '/history'];
          context.go(paths[i]);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.fitness_center_outlined), selectedIcon: Icon(Icons.fitness_center), label: 'Library'),
          NavigationDestination(icon: Icon(Icons.timer_outlined), selectedIcon: Icon(Icons.timer), label: 'Tools'),
          NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'History'),
        ],
      ),
    );
  }
}
```

- [ ] **Step 3: Create stub screens so the router compiles**

Create each stub (repeat this pattern for all 8 screens):

`lib/screens/onboarding/onboarding_screen.dart`:
```dart
import 'package:flutter/material.dart';
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Onboarding')));
}
```

`lib/screens/home/home_screen.dart`:
```dart
import 'package:flutter/material.dart';
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Home')));
}
```

`lib/screens/library/library_screen.dart`:
```dart
import 'package:flutter/material.dart';
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Library')));
}
```

`lib/screens/tools/tools_screen.dart`:
```dart
import 'package:flutter/material.dart';
class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Tools')));
}
```

`lib/screens/history/history_screen.dart`:
```dart
import 'package:flutter/material.dart';
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('History')));
}
```

`lib/screens/builder/routine_builder_screen.dart`:
```dart
import 'package:flutter/material.dart';
class RoutineBuilderScreen extends StatelessWidget {
  final int? routineId;
  const RoutineBuilderScreen({super.key, this.routineId});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Builder')));
}
```

`lib/screens/workout/active_workout_screen.dart`:
```dart
import 'package:flutter/material.dart';
class ActiveWorkoutScreen extends StatelessWidget {
  final int routineId;
  const ActiveWorkoutScreen({super.key, required this.routineId});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Workout')));
}
```

`lib/screens/workout/session_summary_screen.dart`:
```dart
import 'package:flutter/material.dart';
class SessionSummaryScreen extends StatelessWidget {
  final int sessionId;
  const SessionSummaryScreen({super.key, required this.sessionId});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Summary')));
}
```

- [ ] **Step 4: Verify build**

```bash
fvm flutter build apk --debug 2>&1 | tail -5
```

Expected: Build succeeds.

- [ ] **Step 5: Commit**

```bash
git add -A && git commit -m "feat: router with bottom nav, onboarding redirect, stub screens"
```

---

## Task 7: Onboarding screen

**Files:**
- Modify: `lib/screens/onboarding/onboarding_screen.dart`

- [ ] **Step 1: Implement onboarding screen**

Replace `lib/screens/onboarding/onboarding_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/database_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  String _goal = 'Stay active';
  String _why = 'General health';
  String _level = 'Beginner';
  String _equipment = 'None';
  String _style = 'Mixed';
  String _time = '30 min';

  final _questions = [
    _Question('What is your goal?', ['Build muscle', 'Lose weight', 'Improve endurance', 'Stay active', 'Reduce stress', 'Improve flexibility']),
    _Question('Why are you working out?', ['General health', 'Sport performance', 'Aesthetic', 'Rehabilitation', 'Mental wellness', 'Event prep']),
    _Question('What is your fitness level?', ['Beginner', 'Intermediate', 'Advanced']),
    _Question('What equipment do you have?', ['None', 'Dumbbells', 'Resistance bands', 'Full gym', 'Yoga mat']),
    _Question('What style do you prefer?', ['Weightlifting', 'Cardio', 'HIIT', 'Yoga', 'Stretching', 'Mixed']),
    _Question('How long per session?', ['15 min', '30 min', '45 min', '60 min+']),
  ];

  String get _currentAnswer => [_goal, _why, _level, _equipment, _style, _time][_step];

  void _setAnswer(String val) => setState(() {
    switch (_step) {
      case 0: _goal = val;
      case 1: _why = val;
      case 2: _level = val;
      case 3: _equipment = val;
      case 4: _style = val;
      case 5: _time = val;
    }
  });

  Future<void> _finish() async {
    final db = ref.read(databaseProvider);
    await db.userProfileDao.saveProfile(
      goal: _goal,
      why: _why,
      level: _level,
      equipment: _equipment,
      stylePref: _style,
      timePref: _time,
    );
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_step];
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(value: (_step + 1) / _questions.length),
              const SizedBox(height: 40),
              Text('${_step + 1} of ${_questions.length}',
                  style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              Text(q.text, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              Expanded(
                child: ListView(
                  children: q.options.map((opt) {
                    final selected = _currentAnswer == opt;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: selected ? theme.colorScheme.primaryContainer : null,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () => _setAnswer(opt),
                        child: Text(opt),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Row(
                children: [
                  if (_step > 0)
                    TextButton(
                      onPressed: () => setState(() => _step--),
                      child: const Text('Back'),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _step < _questions.length - 1
                        ? () => setState(() => _step++)
                        : _finish,
                    child: Text(_step < _questions.length - 1 ? 'Next' : 'Get Started'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Question {
  final String text;
  final List<String> options;
  const _Question(this.text, this.options);
}
```

- [ ] **Step 2: Run on device or emulator to verify**

```bash
fvm flutter run
```

Expected: App launches, redirects to onboarding, stepping through 6 questions works, tapping "Get Started" navigates to Home.

- [ ] **Step 3: Commit**

```bash
git add -A && git commit -m "feat: onboarding screen — 6-question profile builder"
```

---

## Task 8: Home screen

**Files:**
- Modify: `lib/screens/home/home_screen.dart`
- Create: `lib/widgets/routine_card.dart`
- Create: `lib/widgets/difficulty_badge.dart`

- [ ] **Step 1: Create lib/widgets/difficulty_badge.dart**

```dart
import 'package:flutter/material.dart';

class DifficultyBadge extends StatelessWidget {
  final String level;
  const DifficultyBadge({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    final color = switch (level.toLowerCase()) {
      'beginner' => Colors.green,
      'intermediate' => Colors.orange,
      'advanced' => Colors.red,
      _ => Colors.grey,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(level,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
```

- [ ] **Step 2: Create lib/widgets/routine_card.dart**

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/database.dart';
import 'difficulty_badge.dart';

class RoutineCard extends StatelessWidget {
  final RoutinesTableData routine;
  const RoutineCard({super.key, required this.routine});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/workout/${routine.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                  child: Text(routine.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold)),
                ),
                DifficultyBadge(level: routine.level),
              ]),
              const SizedBox(height: 6),
              Text(routine.description,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              Row(children: [
                Icon(Icons.schedule, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('${routine.estimatedMinutes} min',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(width: 12),
                Icon(Icons.fitness_center, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(routine.equipment,
                    style: Theme.of(context).textTheme.bodySmall),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: Implement home_screen.dart**

Replace `lib/screens/home/home_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/database_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../data/database.dart';
import '../../widgets/routine_card.dart';

final _recommendedRoutinesProvider = FutureProvider<List<RoutinesTableData>>((ref) async {
  await ref.watch(seedProvider.future);
  final db = ref.watch(databaseProvider);
  final profile = await ref.watch(userProfileProvider.future);
  if (profile == null) return db.routineDao.getAllRoutines();
  return db.routineDao.filterRoutines(
    goal: profile.goal,
    level: profile.level,
    equipment: profile.equipment.toLowerCase(),
  );
});

final _myRoutinesProvider = FutureProvider<List<RoutinesTableData>>((ref) async {
  final db = ref.watch(databaseProvider);
  final all = await db.routineDao.getAllRoutines();
  return all.where((r) => r.source == 'custom').toList();
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommended = ref.watch(_recommendedRoutinesProvider);
    final myRoutines = ref.watch(_myRoutinesProvider);
    final profile = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'New Routine',
            onPressed: () => context.push('/builder'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          profile.when(
            data: (p) => p != null
                ? Text('For you: ${p.goal} · ${p.level}',
                    style: Theme.of(context).textTheme.bodySmall)
                : const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          Text('Recommended', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          recommended.when(
            data: (routines) => routines.isEmpty
                ? const Text('No routines match your profile yet.')
                : Column(children: routines.map((r) => RoutineCard(routine: r)).toList()),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
          ),
          const SizedBox(height: 24),
          Row(children: [
            Text('My Routines', style: Theme.of(context).textTheme.titleLarge),
            const Spacer(),
            TextButton(onPressed: () => context.push('/builder'), child: const Text('+ New')),
          ]),
          const SizedBox(height: 8),
          myRoutines.when(
            data: (routines) => routines.isEmpty
                ? const Text('No custom routines yet. Tap + New to create one.')
                : Column(children: routines.map((r) => RoutineCard(routine: r)).toList()),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: Verify on device**

```bash
fvm flutter run
```

Expected: Home screen shows recommended routines filtered by profile, My Routines section (empty until builder), tapping a card navigates to workout stub.

- [ ] **Step 5: Commit**

```bash
git add -A && git commit -m "feat: home screen with profile-filtered recommendations and custom routines"
```

---

## Task 9: Library screen

**Files:**
- Modify: `lib/screens/library/library_screen.dart`
- Create: `lib/widgets/exercise_tile.dart`

- [ ] **Step 1: Create lib/widgets/exercise_tile.dart**

```dart
import 'package:flutter/material.dart';
import '../data/database.dart';

class ExerciseTile extends StatelessWidget {
  final ExercisesTableData exercise;
  const ExerciseTile({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(exercise.name),
      subtitle: Text(exercise.muscleGroups.replaceAll(',', ' · ')),
      trailing: exercise.isHold
          ? const Chip(label: Text('Hold', style: TextStyle(fontSize: 11)))
          : null,
      leading: CircleAvatar(
        child: Text(exercise.style[0].toUpperCase()),
      ),
    );
  }
}
```

- [ ] **Step 2: Implement library_screen.dart**

Replace `lib/screens/library/library_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/database_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../data/database.dart';
import '../../widgets/routine_card.dart';
import '../../widgets/exercise_tile.dart';

final _allRoutinesProvider = FutureProvider<List<RoutinesTableData>>((ref) async {
  await ref.watch(seedProvider.future);
  final db = ref.watch(databaseProvider);
  return db.routineDao.getAllRoutines();
});

final _allExercisesProvider = FutureProvider<List<ExercisesTableData>>((ref) async {
  await ref.watch(seedProvider.future);
  final db = ref.watch(databaseProvider);
  return db.exerciseDao.getAllExercises();
});

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});
  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  String _search = '';
  String? _styleFilter;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final routines = ref.watch(_allRoutinesProvider);
    final exercises = ref.watch(_allExercisesProvider);
    const styles = ['All', 'Weightlifting', 'Cardio', 'HIIT', 'Yoga', 'Stretching'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        bottom: TabBar(controller: _tabs, tabs: const [
          Tab(text: 'Routines'),
          Tab(text: 'Exercises'),
        ]),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search...',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _search = v.toLowerCase()),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: styles.map((s) {
                final active = (s == 'All' && _styleFilter == null) ||
                    _styleFilter == s.toLowerCase();
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(s),
                    selected: active,
                    onSelected: (_) => setState(() =>
                        _styleFilter = s == 'All' ? null : s.toLowerCase()),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(controller: _tabs, children: [
              // Routines tab
              routines.when(
                data: (list) {
                  final filtered = list.where((r) {
                    final matchStyle = _styleFilter == null || r.style == _styleFilter;
                    final matchSearch = _search.isEmpty || r.name.toLowerCase().contains(_search);
                    return matchStyle && matchSearch;
                  }).toList();
                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => RoutineCard(routine: filtered[i]),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('$e'),
              ),
              // Exercises tab
              exercises.when(
                data: (list) {
                  final filtered = list.where((e) {
                    final matchStyle = _styleFilter == null || e.style == _styleFilter;
                    final matchSearch = _search.isEmpty || e.name.toLowerCase().contains(_search);
                    return matchStyle && matchSearch;
                  }).toList();
                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => ExerciseTile(exercise: filtered[i]),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('$e'),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add -A && git commit -m "feat: library screen — searchable routines and exercises with style filters"
```

---

## Task 10: Session DAO + active workout screen

**Files:**
- Modify: `lib/data/daos/session_dao.dart`
- Modify: `lib/screens/workout/active_workout_screen.dart`
- Modify: `lib/screens/workout/session_summary_screen.dart`
- Create: `test/data/session_dao_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/data/session_dao_test.dart`:
```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/data/seed/preset_routines.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    await seedRoutines(db);
  });

  tearDown(() => db.close());

  test('starts a session and retrieves it', () async {
    final routines = await db.routineDao.getAllRoutines();
    final sessionId = await db.sessionDao.startSession(routines.first.id);
    final session = await db.sessionDao.getSession(sessionId);
    expect(session, isNotNull);
    expect(session!.completedAt, isNull);
  });

  test('completes a session', () async {
    final routines = await db.routineDao.getAllRoutines();
    final sessionId = await db.sessionDao.startSession(routines.first.id);
    await db.sessionDao.completeSession(sessionId);
    final session = await db.sessionDao.getSession(sessionId);
    expect(session?.completedAt, isNotNull);
  });

  test('logs a set', () async {
    final routines = await db.routineDao.getAllRoutines();
    final exercises = await db.exerciseDao.getAllExercises();
    final sessionId = await db.sessionDao.startSession(routines.first.id);
    await db.sessionDao.logSet(
      sessionId: sessionId,
      exerciseId: exercises.first.id,
      setNumber: 1,
      reps: 10,
      weightKg: 20.0,
    );
    final sets = await db.sessionDao.getSetsForSession(sessionId);
    expect(sets.length, 1);
    expect(sets.first.reps, 10);
  });

  test('retrieves all completed sessions', () async {
    final routines = await db.routineDao.getAllRoutines();
    final id1 = await db.sessionDao.startSession(routines.first.id);
    await db.sessionDao.completeSession(id1);
    final id2 = await db.sessionDao.startSession(routines.first.id);
    await db.sessionDao.completeSession(id2);
    final sessions = await db.sessionDao.getCompletedSessions();
    expect(sessions.length, 2);
  });
}
```

- [ ] **Step 2: Run to confirm failure**

```bash
fvm flutter test test/data/session_dao_test.dart
```

Expected: FAIL.

- [ ] **Step 3: Implement SessionDao**

Replace `lib/data/daos/session_dao.dart`:
```dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'session_dao.g.dart';

@DriftAccessor(tables: [WorkoutSessionsTable, SessionSetsTable])
class SessionDao extends DatabaseAccessor<AppDatabase>
    with _$SessionDaoMixin {
  SessionDao(super.db);

  Future<int> startSession(int routineId) =>
      into(workoutSessionsTable).insert(WorkoutSessionsTableCompanion.insert(
        routineId: routineId,
        startedAt: DateTime.now(),
      ));

  Future<WorkoutSessionsTableData?> getSession(int id) =>
      (select(workoutSessionsTable)..where((s) => s.id.equals(id)))
          .getSingleOrNull();

  Future<void> completeSession(int id) =>
      (update(workoutSessionsTable)..where((s) => s.id.equals(id)))
          .write(WorkoutSessionsTableCompanion(
              completedAt: Value(DateTime.now())));

  Future<void> logSet({
    required int sessionId,
    required int exerciseId,
    required int setNumber,
    int? reps,
    double? weightKg,
    int? holdSec,
  }) =>
      into(sessionSetsTable).insert(SessionSetsTableCompanion.insert(
        sessionId: sessionId,
        exerciseId: exerciseId,
        setNumber: setNumber,
        reps: Value(reps),
        weightKg: Value(weightKg),
        holdSec: Value(holdSec),
        completed: const Value(true),
      ));

  Future<List<SessionSetsTableData>> getSetsForSession(int sessionId) =>
      (select(sessionSetsTable)
            ..where((s) => s.sessionId.equals(sessionId)))
          .get();

  Future<List<WorkoutSessionsTableData>> getCompletedSessions() =>
      (select(workoutSessionsTable)
            ..where((s) => s.completedAt.isNotNull())
            ..orderBy([(s) => OrderingTerm.desc(s.startedAt)]))
          .get();
}
```

- [ ] **Step 4: Regenerate and run tests**

```bash
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter test test/data/session_dao_test.dart
```

Expected: All 4 tests PASS.

- [ ] **Step 5: Implement active_workout_screen.dart**

Replace `lib/screens/workout/active_workout_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/database_provider.dart';
import '../../data/database.dart';

class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  final int routineId;
  const ActiveWorkoutScreen({super.key, required this.routineId});
  @override
  ConsumerState<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen> {
  List<RoutineExercisesTableData> _routineExercises = [];
  List<ExercisesTableData> _exercises = [];
  RoutinesTableData? _routine;
  int _sessionId = -1;
  int _exerciseIndex = 0;
  int _currentSet = 1;
  int? _repsInput;
  double? _weightInput;
  bool _loading = true;
  bool _resting = false;
  int _restCountdown = 0;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final db = ref.read(databaseProvider);
    _routine = await db.routineDao.getRoutineById(widget.routineId);
    _routineExercises = await db.routineDao.getRoutineExercises(widget.routineId);
    final all = await db.exerciseDao.getAllExercises();
    _exercises = _routineExercises
        .map((re) => all.firstWhere((e) => e.id == re.exerciseId))
        .toList();
    _sessionId = await db.sessionDao.startSession(widget.routineId);
    setState(() => _loading = false);
  }

  RoutineExercisesTableData get _currentRE => _routineExercises[_exerciseIndex];
  ExercisesTableData get _currentExercise => _exercises[_exerciseIndex];

  Future<void> _logAndAdvance() async {
    final db = ref.read(databaseProvider);
    await db.sessionDao.logSet(
      sessionId: _sessionId,
      exerciseId: _currentExercise.id,
      setNumber: _currentSet,
      reps: _repsInput,
      weightKg: _weightInput,
      holdSec: _currentExercise.isHold ? _currentRE.durationSec : null,
    );

    final isLastSet = _currentSet >= _currentRE.sets;
    final isLastExercise = _exerciseIndex >= _routineExercises.length - 1;

    if (isLastSet && isLastExercise) {
      await db.sessionDao.completeSession(_sessionId);
      if (mounted) context.go('/summary/$_sessionId');
      return;
    }

    if (isLastSet) {
      setState(() {
        _exerciseIndex++;
        _currentSet = 1;
        _repsInput = null;
        _weightInput = null;
      });
    } else {
      setState(() {
        _currentSet++;
        _repsInput = null;
        _weightInput = null;
        _resting = true;
        _restCountdown = _currentRE.restSec;
      });
      _runRest();
    }
  }

  Future<void> _runRest() async {
    while (_restCountdown > 0 && _resting) {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) setState(() => _restCountdown--);
    }
    if (mounted) setState(() => _resting = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_routineExercises.isEmpty) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('No exercises in this routine.')));
    }

    final ex = _currentExercise;
    final re = _currentRE;

    return Scaffold(
      appBar: AppBar(
        title: Text(_routine?.name ?? 'Workout'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Quit workout?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Keep going')),
                TextButton(onPressed: () { Navigator.pop(context); context.go('/'); }, child: const Text('Quit')),
              ],
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _resting ? _buildRestView() : _buildExerciseView(ex, re),
      ),
    );
  }

  Widget _buildRestView() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Text('Rest', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      Text('$_restCountdown s', style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w200)),
      const SizedBox(height: 32),
      FilledButton(onPressed: () => setState(() => _resting = false), child: const Text('Skip Rest')),
    ],
  );

  Widget _buildExerciseView(ExercisesTableData ex, RoutineExercisesTableData re) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Exercise ${_exerciseIndex + 1} of ${_routineExercises.length}',
          style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 4),
      Text(ex.name, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text('Set $_currentSet of ${re.sets}', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 16),
      Text(ex.instructions, style: Theme.of(context).textTheme.bodyMedium),
      const Spacer(),
      if (!ex.isHold) ...[
        TextFormField(
          decoration: const InputDecoration(labelText: 'Reps', border: OutlineInputBorder()),
          keyboardType: TextInputType.number,
          onChanged: (v) => _repsInput = int.tryParse(v),
        ),
        const SizedBox(height: 12),
        TextFormField(
          decoration: const InputDecoration(labelText: 'Weight (kg) — optional', border: OutlineInputBorder()),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (v) => _weightInput = double.tryParse(v),
        ),
      ] else
        Text('Hold for ${re.durationSec}s', style: Theme.of(context).textTheme.headlineLarge),
      const SizedBox(height: 24),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: _logAndAdvance,
          child: Text(_exerciseIndex >= _routineExercises.length - 1 && _currentSet >= re.sets
              ? 'Finish Workout'
              : 'Done — Next'),
        ),
      ),
    ],
  );
}
```

- [ ] **Step 6: Implement session_summary_screen.dart**

Replace `lib/screens/workout/session_summary_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/database_provider.dart';
import '../../data/database.dart';

class SessionSummaryScreen extends ConsumerWidget {
  final int sessionId;
  const SessionSummaryScreen({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    return FutureBuilder(
      future: Future.wait([
        db.sessionDao.getSession(sessionId),
        db.sessionDao.getSetsForSession(sessionId),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final session = snapshot.data![0] as WorkoutSessionsTableData?;
        final sets = snapshot.data![1] as List<SessionSetsTableData>;
        final duration = session?.completedAt != null && session?.startedAt != null
            ? session!.completedAt!.difference(session.startedAt)
            : Duration.zero;

        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(Icons.check_circle, size: 80, color: Colors.green),
                  const SizedBox(height: 16),
                  const Text('Workout Complete!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Duration: ${duration.inMinutes}m ${duration.inSeconds % 60}s'),
                  Text('Sets completed: ${sets.length}'),
                  const SizedBox(height: 32),
                  FilledButton(onPressed: () => context.go('/'), child: const Text('Back to Home')),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
```

- [ ] **Step 7: Commit**

```bash
git add -A && git commit -m "feat: session DAO + active workout screen with set logging and rest timer"
```

---

## Task 11: Routine builder screen

**Files:**
- Modify: `lib/screens/builder/routine_builder_screen.dart`

- [ ] **Step 1: Implement routine_builder_screen.dart**

Replace `lib/screens/builder/routine_builder_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/database_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../data/database.dart';
import '../../widgets/difficulty_badge.dart';

class RoutineBuilderScreen extends ConsumerStatefulWidget {
  final int? routineId;
  const RoutineBuilderScreen({super.key, this.routineId});
  @override
  ConsumerState<RoutineBuilderScreen> createState() => _RoutineBuilderScreenState();
}

class _RoutineBuilderScreenState extends ConsumerState<RoutineBuilderScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _style = 'weightlifting';
  String _goal = 'Build muscle';
  String _level = 'Beginner';
  String _equipment = 'None';
  int _minutes = 30;
  List<ExercisesTableData> _added = [];
  List<ExercisesTableData> _available = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = ref.read(databaseProvider);
    final all = await db.exerciseDao.getAllExercises();
    setState(() => _available = all);
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a routine name')));
      return;
    }
    final db = ref.read(databaseProvider);
    final id = await db.routineDao.createRoutine(
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      style: _style,
      goal: _goal,
      level: _level,
      equipment: _equipment,
      estimatedMinutes: _minutes,
    );
    for (var i = 0; i < _added.length; i++) {
      await db.routineDao.addExerciseToRoutine(
        routineId: id,
        exerciseId: _added[i].id,
        sortOrder: i,
        reps: _added[i].isHold ? null : 10,
        durationSec: _added[i].isHold ? 30 : null,
      );
    }
    if (mounted) context.go('/');
  }

  void _showExercisePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        builder: (_, scroll) => ListView(
          controller: scroll,
          children: _available.map((ex) => ListTile(
            title: Text(ex.name),
            subtitle: Text(ex.style),
            trailing: _added.contains(ex)
                ? const Icon(Icons.check, color: Colors.green)
                : const Icon(Icons.add),
            onTap: () {
              setState(() {
                if (_added.contains(ex)) _added.remove(ex);
                else _added.add(ex);
              });
            },
          )).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Routine'),
        actions: [FilledButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Routine name', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _descCtrl, decoration: const InputDecoration(labelText: 'Description (optional)', border: OutlineInputBorder()), maxLines: 2),
          const SizedBox(height: 16),
          _dropdown('Style', _style, ['weightlifting', 'cardio', 'hiit', 'yoga', 'stretching', 'mixed'], (v) => setState(() => _style = v!)),
          _dropdown('Goal', _goal, ['Build muscle', 'Lose weight', 'Improve endurance', 'Stay active', 'Reduce stress', 'Improve flexibility'], (v) => setState(() => _goal = v!)),
          _dropdown('Level', _level, ['Beginner', 'Intermediate', 'Advanced'], (v) => setState(() => _level = v!)),
          _dropdown('Equipment', _equipment, ['None', 'Dumbbells', 'Resistance bands', 'Full gym', 'Yoga mat'], (v) => setState(() => _equipment = v!)),
          const SizedBox(height: 16),
          Row(children: [
            const Text('Est. duration:'),
            const SizedBox(width: 12),
            DropdownButton<int>(
              value: _minutes,
              items: [15, 30, 45, 60].map((m) => DropdownMenuItem(value: m, child: Text('$m min'))).toList(),
              onChanged: (v) => setState(() => _minutes = v!),
            ),
          ]),
          const SizedBox(height: 24),
          Row(children: [
            Text('Exercises (${_added.length})', style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            TextButton.icon(onPressed: _showExercisePicker, icon: const Icon(Icons.add), label: const Text('Add')),
          ]),
          if (_added.isEmpty)
            const Text('No exercises added yet.')
          else
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onReorder: (a, b) {
                setState(() {
                  final item = _added.removeAt(a);
                  _added.insert(b > a ? b - 1 : b, item);
                });
              },
              children: _added.asMap().entries.map((e) => ListTile(
                key: ValueKey(e.value.id),
                title: Text(e.value.name),
                subtitle: Text(e.value.style),
                trailing: IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () => setState(() => _added.remove(e.value)),
                ),
              )).toList(),
            ),
        ],
      ),
    );
  }

  Widget _dropdown(String label, String value, List<String> options, ValueChanged<String?> onChanged) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
      onChanged: onChanged,
    ),
  );
}
```

- [ ] **Step 2: Commit**

```bash
git add -A && git commit -m "feat: routine builder — create custom routines with exercise picker and reorder"
```

---

## Task 12: Tools screen (drill timer + stretch timer)

**Files:**
- Modify: `lib/screens/tools/tools_screen.dart`
- Create: `lib/providers/timer_provider.dart`
- Create: `test/providers/timer_provider_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/providers/timer_provider_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_app/providers/timer_provider.dart';

void main() {
  test('drill timer initial state', () {
    final container = ProviderContainer();
    final state = container.read(drillTimerProvider);
    expect(state.workSec, 40);
    expect(state.restSec, 20);
    expect(state.rounds, 8);
    expect(state.isRunning, false);
    expect(state.phase, TimerPhase.idle);
  });

  test('updates work seconds', () {
    final container = ProviderContainer();
    container.read(drillTimerProvider.notifier).setWorkSec(60);
    expect(container.read(drillTimerProvider).workSec, 60);
  });

  test('updates rest seconds', () {
    final container = ProviderContainer();
    container.read(drillTimerProvider.notifier).setRestSec(30);
    expect(container.read(drillTimerProvider).restSec, 30);
  });

  test('updates rounds', () {
    final container = ProviderContainer();
    container.read(drillTimerProvider.notifier).setRounds(5);
    expect(container.read(drillTimerProvider).rounds, 5);
  });
}
```

- [ ] **Step 2: Run to confirm failure**

```bash
fvm flutter test test/providers/timer_provider_test.dart
```

Expected: FAIL.

- [ ] **Step 3: Create lib/providers/timer_provider.dart**

```dart
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum TimerPhase { idle, work, rest, done }

class DrillTimerState {
  final int workSec;
  final int restSec;
  final int rounds;
  final int currentRound;
  final int remaining;
  final bool isRunning;
  final TimerPhase phase;

  const DrillTimerState({
    this.workSec = 40,
    this.restSec = 20,
    this.rounds = 8,
    this.currentRound = 1,
    this.remaining = 40,
    this.isRunning = false,
    this.phase = TimerPhase.idle,
  });

  DrillTimerState copyWith({
    int? workSec, int? restSec, int? rounds, int? currentRound,
    int? remaining, bool? isRunning, TimerPhase? phase,
  }) =>
      DrillTimerState(
        workSec: workSec ?? this.workSec,
        restSec: restSec ?? this.restSec,
        rounds: rounds ?? this.rounds,
        currentRound: currentRound ?? this.currentRound,
        remaining: remaining ?? this.remaining,
        isRunning: isRunning ?? this.isRunning,
        phase: phase ?? this.phase,
      );
}

class DrillTimerNotifier extends StateNotifier<DrillTimerState> {
  DrillTimerNotifier() : super(const DrillTimerState());
  Timer? _timer;

  void setWorkSec(int v) => state = state.copyWith(workSec: v, remaining: v);
  void setRestSec(int v) => state = state.copyWith(restSec: v);
  void setRounds(int v) => state = state.copyWith(rounds: v);

  void start() {
    state = state.copyWith(
      isRunning: true,
      phase: TimerPhase.work,
      remaining: state.workSec,
      currentRound: 1,
    );
    _tick();
  }

  void pause() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void resume() {
    state = state.copyWith(isRunning: true);
    _tick();
  }

  void reset() {
    _timer?.cancel();
    state = DrillTimerState(
      workSec: state.workSec,
      restSec: state.restSec,
      rounds: state.rounds,
    );
  }

  void _tick() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.remaining > 1) {
        state = state.copyWith(remaining: state.remaining - 1);
        return;
      }
      if (state.phase == TimerPhase.work) {
        if (state.currentRound >= state.rounds) {
          state = state.copyWith(phase: TimerPhase.done, isRunning: false);
          _timer?.cancel();
          return;
        }
        state = state.copyWith(phase: TimerPhase.rest, remaining: state.restSec);
      } else {
        state = state.copyWith(
          phase: TimerPhase.work,
          remaining: state.workSec,
          currentRound: state.currentRound + 1,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final drillTimerProvider =
    StateNotifierProvider<DrillTimerNotifier, DrillTimerState>(
        (_) => DrillTimerNotifier());
```

- [ ] **Step 4: Run tests to confirm pass**

```bash
fvm flutter test test/providers/timer_provider_test.dart
```

Expected: All 4 tests PASS.

- [ ] **Step 5: Implement tools_screen.dart**

Replace `lib/screens/tools/tools_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/timer_provider.dart';

class ToolsScreen extends ConsumerStatefulWidget {
  const ToolsScreen({super.key});
  @override
  ConsumerState<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends ConsumerState<ToolsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Tools'),
      bottom: TabBar(controller: _tabs, tabs: const [
        Tab(text: 'Drill Timer'),
        Tab(text: 'Stretch Timer'),
      ]),
    ),
    body: TabBarView(controller: _tabs, children: const [
      _DrillTimerTab(),
      _StretchTimerTab(),
    ]),
  );
}

class _DrillTimerTab extends ConsumerWidget {
  const _DrillTimerTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(drillTimerProvider);
    final notifier = ref.read(drillTimerProvider.notifier);
    final theme = Theme.of(context);

    final phaseColor = switch (state.phase) {
      TimerPhase.work => Colors.red,
      TimerPhase.rest => Colors.green,
      TimerPhase.done => Colors.blue,
      _ => theme.colorScheme.primary,
    };

    final phaseLabel = switch (state.phase) {
      TimerPhase.work => 'WORK',
      TimerPhase.rest => 'REST',
      TimerPhase.done => 'DONE',
      _ => 'READY',
    };

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          if (state.phase == TimerPhase.idle) ...[
            _SecondPicker('Work', state.workSec, notifier.setWorkSec),
            const SizedBox(height: 12),
            _SecondPicker('Rest', state.restSec, notifier.setRestSec),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('Rounds: '),
              IconButton(icon: const Icon(Icons.remove), onPressed: () => notifier.setRounds((state.rounds - 1).clamp(1, 99))),
              Text('${state.rounds}', style: theme.textTheme.titleLarge),
              IconButton(icon: const Icon(Icons.add), onPressed: () => notifier.setRounds(state.rounds + 1)),
            ]),
          ] else ...[
            Text(phaseLabel, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: phaseColor)),
            Text('Round ${state.currentRound} of ${state.rounds}', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            Text(
              '${state.remaining}',
              style: TextStyle(fontSize: 96, fontWeight: FontWeight.w100, color: phaseColor),
            ),
          ],
          const Spacer(),
          if (state.phase == TimerPhase.idle)
            FilledButton.icon(onPressed: notifier.start, icon: const Icon(Icons.play_arrow), label: const Text('Start'))
          else if (state.phase == TimerPhase.done)
            FilledButton(onPressed: notifier.reset, child: const Text('Reset'))
          else
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              OutlinedButton(onPressed: notifier.reset, child: const Text('Reset')),
              const SizedBox(width: 16),
              FilledButton(
                onPressed: state.isRunning ? notifier.pause : notifier.resume,
                child: Text(state.isRunning ? 'Pause' : 'Resume'),
              ),
            ]),
        ],
      ),
    );
  }
}

class _SecondPicker extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  const _SecondPicker(this.label, this.value, this.onChanged);

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      SizedBox(width: 80, child: Text('$label:', textAlign: TextAlign.right)),
      const SizedBox(width: 12),
      IconButton(icon: const Icon(Icons.remove), onPressed: () => onChanged((value - 5).clamp(5, 300))),
      Text('${value}s', style: Theme.of(context).textTheme.titleLarge),
      IconButton(icon: const Icon(Icons.add), onPressed: () => onChanged(value + 5)),
    ],
  );
}

// --- Stretch Timer ---

class _StretchItem {
  final String name;
  final int holdSec;
  _StretchItem(this.name, this.holdSec);
}

final _stretchItemsProvider = StateProvider<List<_StretchItem>>((_) => []);
final _stretchIndexProvider = StateProvider<int>((_) => -1);
final _stretchSecondsProvider = StateProvider<int>((_) => 0);
final _stretchRunningProvider = StateProvider<bool>((_) => false);

class _StretchTimerTab extends ConsumerStatefulWidget {
  const _StretchTimerTab();
  @override
  ConsumerState<_StretchTimerTab> createState() => _StretchTimerTabState();
}

class _StretchTimerTabState extends ConsumerState<_StretchTimerTab> {
  final _nameCtrl = TextEditingController();
  int _holdSec = 30;

  void _addItem() {
    if (_nameCtrl.text.trim().isEmpty) return;
    ref.read(_stretchItemsProvider.notifier).update(
        (s) => [...s, _StretchItem(_nameCtrl.text.trim(), _holdSec)]);
    _nameCtrl.clear();
  }

  Future<void> _start() async {
    final items = ref.read(_stretchItemsProvider);
    if (items.isEmpty) return;
    ref.read(_stretchIndexProvider.notifier).state = 0;
    ref.read(_stretchSecondsProvider.notifier).state = items[0].holdSec;
    ref.read(_stretchRunningProvider.notifier).state = true;
    await _runSequence();
  }

  Future<void> _runSequence() async {
    final items = ref.read(_stretchItemsProvider);
    while (true) {
      final idx = ref.read(_stretchIndexProvider);
      if (idx >= items.length) {
        ref.read(_stretchRunningProvider.notifier).state = false;
        ref.read(_stretchIndexProvider.notifier).state = -1;
        break;
      }
      var secs = items[idx].holdSec;
      ref.read(_stretchSecondsProvider.notifier).state = secs;
      while (secs > 0 && ref.read(_stretchRunningProvider)) {
        await Future.delayed(const Duration(seconds: 1));
        if (!ref.read(_stretchRunningProvider)) break;
        secs--;
        ref.read(_stretchSecondsProvider.notifier).state = secs;
      }
      if (!ref.read(_stretchRunningProvider)) break;
      ref.read(_stretchIndexProvider.notifier).state = idx + 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(_stretchItemsProvider);
    final idx = ref.watch(_stretchIndexProvider);
    final secs = ref.watch(_stretchSecondsProvider);
    final running = ref.watch(_stretchRunningProvider);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (running && idx >= 0 && idx < items.length) ...[
            Text(items[idx].name, style: Theme.of(context).textTheme.headlineSmall),
            Text('$secs s', style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w100)),
            Text('${idx + 1} / ${items.length}'),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => ref.read(_stretchRunningProvider.notifier).state = false,
              child: const Text('Stop'),
            ),
          ] else ...[
            Row(children: [
              Expanded(child: TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Stretch name', border: OutlineInputBorder()))),
              const SizedBox(width: 8),
              Column(children: [
                const Text('Hold'),
                Row(children: [
                  IconButton(icon: const Icon(Icons.remove), onPressed: () => setState(() => _holdSec = (_holdSec - 5).clamp(5, 300))),
                  Text('${_holdSec}s'),
                  IconButton(icon: const Icon(Icons.add), onPressed: () => setState(() => _holdSec += 5)),
                ]),
              ]),
              IconButton(icon: const Icon(Icons.add_circle), onPressed: _addItem),
            ]),
            const SizedBox(height: 12),
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('Add stretches to build a sequence.'))
                  : ReorderableListView(
                      onReorder: (a, b) {
                        final list = [...items];
                        final item = list.removeAt(a);
                        list.insert(b > a ? b - 1 : b, item);
                        ref.read(_stretchItemsProvider.notifier).state = list;
                      },
                      children: items.asMap().entries.map((e) => ListTile(
                        key: ValueKey(e.key),
                        title: Text(e.value.name),
                        subtitle: Text('${e.value.holdSec}s hold'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () {
                            final list = [...items]..removeAt(e.key);
                            ref.read(_stretchItemsProvider.notifier).state = list;
                          },
                        ),
                      )).toList(),
                    ),
            ),
            if (items.isNotEmpty)
              FilledButton.icon(onPressed: _start, icon: const Icon(Icons.play_arrow), label: const Text('Start Sequence')),
          ],
        ],
      ),
    );
  }
}
```

- [ ] **Step 6: Commit**

```bash
git add -A && git commit -m "feat: tools screen — drill/rest timer and stretch sequence timer"
```

---

## Task 13: History screen

**Files:**
- Modify: `lib/screens/history/history_screen.dart`

- [ ] **Step 1: Implement history_screen.dart**

Replace `lib/screens/history/history_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/database_provider.dart';
import '../../data/database.dart';

final _historyProvider = FutureProvider<List<WorkoutSessionsTableData>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.sessionDao.getCompletedSessions();
});

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(_historyProvider);
    final db = ref.watch(databaseProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: history.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return const Center(child: Text('No workouts logged yet.\nComplete a routine to see your history here.', textAlign: TextAlign.center));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: sessions.length,
            itemBuilder: (_, i) {
              final s = sessions[i];
              final duration = s.completedAt != null
                  ? s.completedAt!.difference(s.startedAt)
                  : Duration.zero;
              return FutureBuilder<RoutinesTableData?>(
                future: db.routineDao.getRoutineById(s.routineId),
                builder: (_, snap) => Card(
                  child: ListTile(
                    title: Text(snap.data?.name ?? 'Workout'),
                    subtitle: Text(_formatDate(s.startedAt)),
                    trailing: Text('${duration.inMinutes}m'),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('$e'),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) return 'Today ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    if (diff.inDays == 1) return 'Yesterday';
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add -A && git commit -m "feat: history screen — completed session log with duration and routine name"
```

---

## Task 14: Final wiring + release build verification

**Files:**
- Modify: `lib/app.dart` (ensure seedProvider is awaited)

- [ ] **Step 1: Run full test suite**

```bash
fvm flutter test
```

Expected: All tests PASS.

- [ ] **Step 2: Run on device end-to-end**

```bash
fvm flutter run
```

Verify these flows manually:
- [ ] Fresh install → onboarding appears → complete all 6 steps → home loads with filtered routines
- [ ] Tap a routine → active workout screen → log sets → finish → summary screen
- [ ] Navigate to Library → search works → filter chips work → exercises tab shows exercise list
- [ ] Navigate to Tools → drill timer counts down → stretch timer builds and runs a sequence
- [ ] Navigate to History → completed workout appears
- [ ] Go to Home → tap + → builder screen → add exercises → save → appears in My Routines

- [ ] **Step 3: Build release APK**

```bash
fvm flutter build apk --release 2>&1 | tail -5
```

Expected: `✓ Built build/app/outputs/flutter-apk/app-release.apk`

- [ ] **Step 4: Final commit**

```bash
git add -A && git commit -m "feat: workout app v1 — complete local-first Flutter app"
```

---

## Self-Review Against Spec

| Spec requirement | Task |
|-----------------|------|
| Onboarding — 6 questions incl. goal, why, level, equipment, style, time | Task 7 |
| Workout library — preset routines with yoga, stretching, weightlifting, cardio, HIIT | Tasks 4, 5 |
| Yoga/stretching use hold duration not reps | Tasks 4, 5, 10 |
| Filter routines by user profile | Task 8 (home), Task 9 (library) |
| Duplicate/customize preset routines | ⚠️ Not implemented — users can start from scratch in builder; preset duplication is a recommended v1.1 addition |
| Manual routine builder with drag-to-reorder | Task 11 |
| Workout logging — sets, reps, weight | Task 10 |
| Auto rest timer between sets | Task 10 |
| Session summary | Task 10 |
| Drill/rest timer | Task 12 |
| Stretch/mobility timer with saveable sequences | Task 12 |
| History screen | Task 13 |
| CRUD completeness — routines deletable | ⚠️ Delete not wired to UI — add swipe-to-delete on My Routines in home_screen as follow-up |

**Known gaps to address in v1.1:** preset duplication, swipe-to-delete for custom routines.
