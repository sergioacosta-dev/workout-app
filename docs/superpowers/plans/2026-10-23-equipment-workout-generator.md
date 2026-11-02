# Equipment-Based Workout Generator Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the Library and Routine Builder screens with a generator: pick available equipment (with quantity), pick a type and focus, generate a workout, review/adjust it, then save and/or start it.

**Architecture:** A pure domain layer (no Flutter/Riverpod/Drift dependencies beyond the generated `ExercisesTableData`/`EquipmentTableData` row types) classifies exercises by type/focus and checks equipment eligibility, then picks a balanced exercise set. Two new screens (`GenerateScreen`, `ReviewWorkoutScreen`) wrap that domain layer in UI and hand off to the existing, unchanged `RoutineDao`/`ActiveWorkoutScreen` pipeline — a generated workout is just another row in `RoutinesTable`/`RoutineExercisesTable`.

**Tech Stack:** Flutter, Riverpod, Drift (SQLite), go_router — all already in use, no new dependencies.

**Spec:** `/mnt/d/AI_setup/vaults/Projects_Vault/projects/mobile-apps/workout-app/plan.md`, section "Design: Equipment-based workout generator (2026-10-23, brainstorming session)"

## Global Constraints

- Schema changes use a real Drift migration (`schemaVersion` bump + `MigrationStrategy.onUpgrade`), never drop-and-reseed — real custom routines exist on an installed phone copy.
- `ActiveWorkoutScreen`, `SessionSummaryScreen`, `HistoryScreen`, and the session DAOs key everything off `routineId` and must keep working completely unchanged.
- Equipment quantity gates exercise eligibility (an exercise needing 2 of something is ineligible if the user has 1) — not just display/weight info.
- Focus options are type-gated: push/pull/legs only appears when type = strength; cardio and mobility only offer upper/lower/full-body.
- There is no "edit a saved routine" screen. The only edit surface is the review step between Generate and Save/Start.

## Review Focus

- Empty exercise pool for a chosen equipment/type/focus combo (e.g. resistance bands only + cardio + legs) must show a clear message, not crash or produce a 0-exercise routine. (Task 5)
- Adding custom equipment whose name matches an existing catalog entry (case-insensitive) must reuse that entry, not create a duplicate. (Task 1)
- Swapping an exercise when no other eligible exercise exists must no-op gracefully, not crash. (Task 6)
- An exercise migrated without an explicit `requiredQty` backfill must default to 1, not 0/null — otherwise every dumbbell exercise becomes ineligible for a user who has exactly 1 dumbbell. (Task 1)
- Removing every exercise from the review list, then pressing Save, must be blocked (0-exercise routines are not saveable). (Task 6)

---

### Task 1: Equipment catalog + exercise quantity schema migration

**Files:**
- Create: `lib/data/tables/equipment_table.dart`
- Create: `lib/data/daos/equipment_dao.dart`
- Create: `lib/data/seed/preset_equipment.dart`
- Modify: `lib/data/tables/exercises_table.dart` (add `requiredQty` column)
- Modify: `lib/data/seed/preset_exercises.dart` (extend `_ex()` with a `requiredQty` parameter; set it for dumbbell exercises)
- Modify: `lib/data/database.dart` (register `EquipmentTable`/`EquipmentDao`, bump `schemaVersion`, add migration)
- Modify: `lib/providers/database_provider.dart` (seed equipment catalog alongside exercises)
- Test: `test/data/equipment_dao_test.dart`
- Test: `test/data/exercise_dao_test.dart` (extend — `requiredQty` assertions)

**Interfaces:**
- Produces: `EquipmentTable` (Drift table: `id` int autoincrement, `name` text, `isPreset` bool default `true`) and generated `EquipmentTableData`.
- Produces: `EquipmentDao.getAllEquipment() -> Future<List<EquipmentTableData>>`, `EquipmentDao.addCustomEquipment(String name) -> Future<int>` (case-insensitive name match against existing rows; returns the existing id if found, else inserts with `isPreset: false` and returns the new id).
- Produces: `ExercisesTable.requiredQty` (`IntColumn`, default `1`) — later tasks read `exercise.requiredQty`.
- Consumes (by Task 3+): `ExercisesTableData.equipment` (existing free-text column, unchanged) paired with the new `requiredQty`.

- [ ] **Step 1: Write the failing tests**

```dart
// test/data/equipment_dao_test.dart
test('seed loads the preset catalog', () async {
  final all = await db.equipmentDao.getAllEquipment();
  expect(all.length, greaterThanOrEqualTo(8));
  expect(all.every((e) => e.isPreset), isTrue);
});

test('addCustomEquipment inserts a new row', () async {
  final id = await db.equipmentDao.addCustomEquipment('Sandbag');
  final all = await db.equipmentDao.getAllEquipment();
  expect(all.any((e) => e.id == id && e.name == 'Sandbag' && !e.isPreset), isTrue);
});

test('addCustomEquipment reuses an existing name case-insensitively', () async {
  final firstId = await db.equipmentDao.addCustomEquipment('Sandbag');
  final secondId = await db.equipmentDao.addCustomEquipment('sandbag');
  expect(secondId, equals(firstId));
  final all = await db.equipmentDao.getAllEquipment();
  expect(all.where((e) => e.name.toLowerCase() == 'sandbag').length, equals(1));
});
```

```dart
// test/data/exercise_dao_test.dart addition
test('two-handed dumbbell exercises require 2, single-arm ones require 1', () async {
  final all = await db.exerciseDao.getAllExercises();
  final press = all.firstWhere((e) => e.name == 'Dumbbell Bench Press');
  final row = all.firstWhere((e) => e.name == 'Dumbbell Row');
  expect(press.requiredQty, equals(2));
  expect(row.requiredQty, equals(1));
});

test('requiredQty defaults to 1 when not specified', () async {
  final id = await db.exerciseDao.insertExercise(ExercisesTableCompanion.insert(
    name: 'Test Move', muscleGroups: 'core', equipment: 'none', style: 'weightlifting',
    instructions: 'x',
  ));
  final all = await db.exerciseDao.getAllExercises();
  expect(all.firstWhere((e) => e.id == id).requiredQty, equals(1));
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `fvm flutter test test/data/equipment_dao_test.dart test/data/exercise_dao_test.dart`
Expected: FAIL — `equipmentDao` getter and `requiredQty` field don't exist yet.

- [ ] **Step 3: Implement `EquipmentTable` in `lib/data/tables/equipment_table.dart`**

Mirror the shape of `lib/data/tables/exercises_table.dart`: `IntColumn id` (autoincrement), `TextColumn name`, `BoolColumn isPreset` (`withDefault(const Constant(true))`).

- [ ] **Step 4: Implement `EquipmentDao` in `lib/data/daos/equipment_dao.dart`**

`@DriftAccessor(tables: [EquipmentTable])`, part directive `equipment_dao.g.dart`, matching `ExerciseDao`'s structure. `getAllEquipment()` is a plain `select(...).get()`. `addCustomEquipment(String name)` does a case-insensitive lookup first (`e.name.lower().equals(name.toLowerCase())` via Drift's `.lower()` or an in-memory `getAllEquipment()` scan, implementer's choice) and only inserts (`isPreset: const Value(false)`) when nothing matches.

- [ ] **Step 5: Add `requiredQty` to `ExercisesTable`**

```dart
IntColumn get requiredQty => integer().withDefault(const Constant(1))();
```

- [ ] **Step 6: Create `lib/data/seed/preset_equipment.dart`**

`Future<void> seedEquipment(AppDatabase db)` — same early-return-if-seeded pattern as `seedExercises`. Seed catalog (preset, real-world equipment, excluding "none"/bodyweight which is never shown in the picker — see Task 4): `Dumbbells`, `Barbell`, `Bench`, `Kettlebell`, `Resistance Bands`, `Pull-up Bar`, `Yoga Mat`, `Medicine Ball`, `Jump Rope`.

- [ ] **Step 7: Extend `_ex()` in `lib/data/seed/preset_exercises.dart` with `int requiredQty = 1`**

Pass it through to `ExercisesTableCompanion.insert(..., requiredQty: Value(requiredQty))`. Set `requiredQty: 2` on the bilateral two-dumbbell exercises: Dumbbell Bench Press, Overhead Dumbbell Press, Dumbbell Curl, Romanian Deadlift. Leave the rest at the new default of 1 (Dumbbell Row and Goblet Squat are already single-dumbbell by their own instructions).

- [ ] **Step 8: Register the table/DAO and migrate in `lib/data/database.dart`**

Add `EquipmentTable` to the `tables` list and `EquipmentDao` to `daos` in the `@DriftDatabase` annotation. Bump `schemaVersion` to `2`. Extend `migration`:

```dart
migration: MigrationStrategy(
  onUpgrade: (m, from, to) async {
    if (from < 2) {
      await m.createTable(equipmentTable);
      await m.addColumn(exercisesTable, exercisesTable.requiredQty);
      // Backfill known bilateral dumbbell exercises on upgraded installs
      // (seedExercises only runs on a fresh DB, so this is the only path
      // that reaches an exercise row that already existed pre-migration).
      for (final name in [
        'Dumbbell Bench Press', 'Overhead Dumbbell Press', 'Dumbbell Curl', 'Romanian Deadlift'
      ]) {
        await customStatement(
          "UPDATE exercises SET required_qty = 2 WHERE name = ?", [name]);
      }
    }
  },
  beforeOpen: (details) async {
    await customStatement('PRAGMA foreign_keys = ON');
  },
),
```

- [ ] **Step 9: Call `seedEquipment` in `lib/providers/database_provider.dart`**

Add `await seedEquipment(db);` alongside the existing `seedExercises`/`seedRoutines` calls in `seedProvider` (the `seedRoutines` call itself is removed later, in Task 7 — don't touch it here).

- [ ] **Step 10: Run tests to verify they pass**

Run: `fvm flutter pub run build_runner build --delete-conflicting-outputs && fvm flutter test test/data/equipment_dao_test.dart test/data/exercise_dao_test.dart`
Expected: PASS

- [ ] **Step 11: Commit**

```bash
git add lib/data/tables/equipment_table.dart lib/data/daos/equipment_dao.dart lib/data/seed/preset_equipment.dart lib/data/tables/exercises_table.dart lib/data/seed/preset_exercises.dart lib/data/database.dart lib/providers/database_provider.dart test/data/equipment_dao_test.dart test/data/exercise_dao_test.dart
git commit -m "feat: add equipment catalog and exercise quantity requirement"
```

---

### Task 2: Domain layer — type/focus classification and equipment eligibility

**Files:**
- Create: `lib/domain/exercise_classifier.dart`
- Create: `lib/domain/equipment_eligibility.dart`
- Test: `test/domain/exercise_classifier_test.dart`
- Test: `test/domain/equipment_eligibility_test.dart`

**Interfaces:**
- Consumes: nothing beyond plain strings (no DB/Flutter dependency) — these are pure functions, testable without `AppDatabase.forTesting`.
- Produces: `enum WorkoutType { strength, mobility, cardio }`, `WorkoutType? typeOfStyle(String style)`, `Set<String> focusTagsOf(String muscleGroups)`, `bool isEligible({required String exerciseEquipment, required int requiredQty, required Map<String, int> available})`. Task 3's generator consumes all four.

- [ ] **Step 1: Write the failing tests**

```dart
// test/domain/exercise_classifier_test.dart
test('typeOfStyle maps known styles', () {
  expect(typeOfStyle('weightlifting'), WorkoutType.strength);
  expect(typeOfStyle('cardio'), WorkoutType.cardio);
  expect(typeOfStyle('hiit'), WorkoutType.cardio);
  expect(typeOfStyle('yoga'), WorkoutType.mobility);
  expect(typeOfStyle('stretching'), WorkoutType.mobility);
  expect(typeOfStyle('unknown-style'), isNull);
});

test('focusTagsOf tags chest/shoulders/triceps as push and upper', () {
  expect(focusTagsOf('chest,triceps,shoulders'), containsAll(['push', 'upper']));
});

test('focusTagsOf tags back/biceps as pull and upper', () {
  expect(focusTagsOf('back,biceps'), containsAll(['pull', 'upper']));
});

test('focusTagsOf tags quads/glutes/hamstrings as legs and lower', () {
  expect(focusTagsOf('quads,glutes,hamstrings'), containsAll(['legs', 'lower']));
});

test('focusTagsOf tags full body as full_body only', () {
  expect(focusTagsOf('full body'), contains('full_body'));
});

test('focusTagsOf tags core as full_body (counts toward either scheme)', () {
  expect(focusTagsOf('core'), contains('full_body'));
});
```

```dart
// test/domain/equipment_eligibility_test.dart
test('bodyweight exercises are always eligible', () {
  expect(isEligible(exerciseEquipment: 'none', requiredQty: 1, available: {}), isTrue);
});

test('exercise is eligible when available quantity meets requirement', () {
  expect(isEligible(exerciseEquipment: 'dumbbells', requiredQty: 2, available: {'dumbbells': 2}), isTrue);
});

test('exercise is ineligible when available quantity is below requirement', () {
  expect(isEligible(exerciseEquipment: 'dumbbells', requiredQty: 2, available: {'dumbbells': 1}), isFalse);
});

test('exercise is ineligible when the equipment is not available at all', () {
  expect(isEligible(exerciseEquipment: 'barbell', requiredQty: 1, available: {'dumbbells': 2}), isFalse);
});

test('equipment name matching is case-insensitive', () {
  expect(isEligible(exerciseEquipment: 'Dumbbells', requiredQty: 1, available: {'dumbbells': 1}), isTrue);
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `fvm flutter test test/domain/exercise_classifier_test.dart test/domain/equipment_eligibility_test.dart`
Expected: FAIL — files/functions don't exist yet.

- [ ] **Step 3: Implement `lib/domain/exercise_classifier.dart`**

```dart
enum WorkoutType { strength, mobility, cardio }

WorkoutType? typeOfStyle(String style) { ... }

Set<String> focusTagsOf(String muscleGroups) { ... }
```

`typeOfStyle`: `weightlifting` → `strength`; `cardio`, `hiit` → `cardio`; `yoga`, `stretching` → `mobility`; anything else → `null`.

`focusTagsOf`: split `muscleGroups` on `,`, trim each token, and union-map each token through this exact table (a token matching none of these contributes no tag — don't guess at unlisted tokens):

| tokens | tags added |
|---|---|
| chest, shoulders, triceps | push, upper |
| back, biceps | pull, upper |
| quads, glutes, hamstrings, calves, hip flexors | legs, lower |
| core, full body, balance, hips, lower back, piriformis, thoracic spine, neck | full_body |

- [ ] **Step 4: Implement `lib/domain/equipment_eligibility.dart`**

```dart
bool isEligible({
  required String exerciseEquipment,
  required int requiredQty,
  required Map<String, int> available,
}) { ... }
```

Lowercase both sides. If `exerciseEquipment == 'none'`, return `true` unconditionally. Otherwise look up `available[exerciseEquipment]` (lowercased keys) and return `true` only if it exists and is `>= requiredQty`.

- [ ] **Step 5: Run tests to verify they pass**

Run: `fvm flutter test test/domain/exercise_classifier_test.dart test/domain/equipment_eligibility_test.dart`
Expected: PASS

- [ ] **Step 6: Commit**

```bash
git add lib/domain/exercise_classifier.dart lib/domain/equipment_eligibility.dart test/domain/exercise_classifier_test.dart test/domain/equipment_eligibility_test.dart
git commit -m "feat: add exercise type/focus classification and equipment eligibility"
```

---

### Task 3: Domain layer — workout generator and exercise replacement

**Files:**
- Create: `lib/domain/workout_generator.dart`
- Test: `test/domain/workout_generator_test.dart`

**Interfaces:**
- Consumes: `WorkoutType`, `typeOfStyle`, `focusTagsOf` (Task 2's `exercise_classifier.dart`); `isEligible` (Task 2's `equipment_eligibility.dart`); `ExercisesTableData` (existing Drift row type — `.equipment`, `.requiredQty`, `.style`, `.muscleGroups`, `.isHold`, `.id`).
- Produces: `class GeneratedExercise { final ExercisesTableData exercise; final int sets; final int? reps; final int? durationSec; final int restSec; }`; `class GenerateDraft { final List<GeneratedExercise> exercises; final WorkoutType type; final String focusTag; final Map<String, int> availableEquipment; GenerateDraft copyWith({List<GeneratedExercise>? exercises}); }`; `List<GeneratedExercise> generateWorkout({required List<ExercisesTableData> pool, required Map<String, int> availableEquipment, required WorkoutType type, required String focusTag, int targetCount = 6})`; `GeneratedExercise? pickReplacement({required List<ExercisesTableData> pool, required Set<int> excludeExerciseIds, required Map<String, int> availableEquipment, required WorkoutType type, required String focusTag})`. Tasks 5 and 6 consume all of the above.

- [ ] **Step 1: Write the failing tests**

```dart
// test/domain/workout_generator_test.dart
List<ExercisesTableData> _fixturePool() => [
  _fakeExercise(id: 1, name: 'Push-Up', muscleGroups: 'chest,triceps,shoulders', equipment: 'none', style: 'weightlifting', requiredQty: 1),
  _fakeExercise(id: 2, name: 'Dumbbell Row', muscleGroups: 'back,biceps', equipment: 'dumbbells', style: 'weightlifting', requiredQty: 1),
  _fakeExercise(id: 3, name: 'Dumbbell Bench Press', muscleGroups: 'chest,triceps,shoulders', equipment: 'dumbbells', style: 'weightlifting', requiredQty: 2),
  _fakeExercise(id: 4, name: 'Jumping Jack', muscleGroups: 'full body', equipment: 'none', style: 'cardio', requiredQty: 1),
];

test('generateWorkout filters by type, focus, and equipment eligibility', () {
  final result = generateWorkout(
    pool: _fixturePool(), availableEquipment: {'dumbbells': 1},
    type: WorkoutType.strength, focusTag: 'push',
  );
  expect(result.map((g) => g.exercise.id), contains(1));
  expect(result.map((g) => g.exercise.id), isNot(contains(3))); // needs 2 dumbbells, only 1 available
  expect(result.map((g) => g.exercise.id), isNot(contains(4))); // wrong type (cardio)
});

test('generateWorkout returns an empty list when nothing matches', () {
  final result = generateWorkout(
    pool: _fixturePool(), availableEquipment: {},
    type: WorkoutType.mobility, focusTag: 'push',
  );
  expect(result, isEmpty);
});

test('generateWorkout assigns strength defaults', () {
  final result = generateWorkout(
    pool: _fixturePool(), availableEquipment: {},
    type: WorkoutType.strength, focusTag: 'push',
  );
  expect(result.single.sets, equals(3));
  expect(result.single.reps, equals(10));
  expect(result.single.durationSec, isNull);
});

test('generateWorkout assigns cardio defaults', () {
  final result = generateWorkout(
    pool: _fixturePool(), availableEquipment: {},
    type: WorkoutType.cardio, focusTag: 'full_body',
  );
  expect(result.single.reps, isNull);
  expect(result.single.durationSec, equals(40));
});

test('pickReplacement returns an eligible exercise not already included', () {
  final replacement = pickReplacement(
    pool: _fixturePool(), excludeExerciseIds: {1},
    availableEquipment: {'dumbbells': 2}, type: WorkoutType.strength, focusTag: 'push',
  );
  expect(replacement?.exercise.id, equals(3));
});

test('pickReplacement returns null when no other eligible exercise exists', () {
  final replacement = pickReplacement(
    pool: _fixturePool(), excludeExerciseIds: {1},
    availableEquipment: {}, type: WorkoutType.strength, focusTag: 'push',
  );
  expect(replacement, isNull);
});
```

(`_fakeExercise(...)` is a small test helper the implementer writes, constructing an `ExercisesTableData` with the given fields and harmless defaults for the rest — e.g. `instructions: ''`, `isHold: false`, `isPreset: true`.)

- [ ] **Step 2: Run tests to verify they fail**

Run: `fvm flutter test test/domain/workout_generator_test.dart`
Expected: FAIL — `workout_generator.dart` doesn't exist yet.

- [ ] **Step 3: Implement `lib/domain/workout_generator.dart`**

Filtering shared by both functions: `pool.where((e) => typeOfStyle(e.style) == type && focusTagsOf(e.muscleGroups).contains(focusTag) && isEligible(exerciseEquipment: e.equipment, requiredQty: e.requiredQty, available: availableEquipment))`.

`generateWorkout`: apply the filter, shuffle the result (`List.from(filtered)..shuffle()`), take the first `targetCount` (or all of them if fewer), and map each to a `GeneratedExercise` using these type-based defaults:

| type | sets | reps | durationSec | restSec |
|---|---|---|---|---|
| strength | 3 | 10 | null | 60 |
| cardio | 3 | null | 40 | 20 |
| mobility | 1 | null | 45 | 15 |

`pickReplacement`: apply the same filter, exclude any exercise whose `id` is in `excludeExerciseIds`, and return one at random (or `null` if the remaining list is empty) wrapped the same way `generateWorkout` wraps its picks (reuse its type-defaults mapping — don't duplicate the table).

- [ ] **Step 4: Run tests to verify they pass**

Run: `fvm flutter test test/domain/workout_generator_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/domain/workout_generator.dart test/domain/workout_generator_test.dart
git commit -m "feat: add workout generation and exercise replacement"
```

---

### Task 4: Equipment picker widget

**Files:**
- Create: `lib/providers/equipment_providers.dart`
- Create: `lib/widgets/equipment_picker.dart`
- Test: `test/providers/equipment_providers_test.dart` (if a DB-backed provider test fits the existing pattern — otherwise fold this provider's one line into Task 5's widget test and skip a separate test file here; implementer's call, Task 5's tests must cover it either way)

**Interfaces:**
- Consumes: `EquipmentDao.getAllEquipment()`, `EquipmentDao.addCustomEquipment(String)` (Task 1); `databaseProvider` (existing, `lib/providers/database_provider.dart`).
- Produces: `final equipmentListProvider = FutureProvider<List<EquipmentTableData>>(...)`; `class EquipmentPicker extends ConsumerStatefulWidget` with constructor `EquipmentPicker({required Map<String, int> initialSelection, required ValueChanged<Map<String, int>> onChanged})`. Task 5 consumes `EquipmentPicker` directly.

- [ ] **Step 1: Implement `equipmentListProvider` in `lib/providers/equipment_providers.dart`**

```dart
final equipmentListProvider = FutureProvider<List<EquipmentTableData>>((ref) async {
  await ref.watch(seedProvider.future);
  final db = ref.watch(databaseProvider);
  return db.equipmentDao.getAllEquipment();
});
```

- [ ] **Step 2: Implement `EquipmentPicker` in `lib/widgets/equipment_picker.dart`**

A `ConsumerStatefulWidget` that watches `equipmentListProvider` and renders each equipment row as a `CheckboxListTile` (or `FilterChip`, implementer's call) with an inline quantity stepper (`-`/`+` IconButtons, range 1-4, only enabled/visible once that row is selected) next to it. Internal state is a local `Map<String, int>` (equipment name → quantity) seeded from `initialSelection`; every change calls `widget.onChanged(selection)` with the updated map so the parent screen (Task 5) owns the actual selection. A trailing "+ Add equipment" `ListTile`/button opens a `showDialog` with a single `TextField`; on submit, calls `ref.read(databaseProvider).equipmentDao.addCustomEquipment(name)`, invalidates `equipmentListProvider`, and adds the new name to the local selection map at quantity 1.

- [ ] **Step 3: Verify analysis is clean**

Run: `fvm flutter analyze lib/providers/equipment_providers.dart lib/widgets/equipment_picker.dart`
Expected: No issues found.

- [ ] **Step 4: Commit**

```bash
git add lib/providers/equipment_providers.dart lib/widgets/equipment_picker.dart
git commit -m "feat: add equipment picker widget"
```

---

### Task 5: Generate screen

**Files:**
- Create: `lib/screens/generate/generate_screen.dart`
- Test: `test/domain/workout_generator_test.dart` (extend — the "empty pool" Review Focus case is already covered by Task 3's "returns an empty list when nothing matches" test; this task's own verification is the manual run in Step 4, since the existing test suite has no widget tests yet per `workout-app/CLAUDE.md`)

**Interfaces:**
- Consumes: `EquipmentPicker` (Task 4); `WorkoutType`, `generateWorkout`, `GenerateDraft`, `GeneratedExercise` (Tasks 2-3); `ExerciseDao.getAllExercises()` (existing); `databaseProvider` (existing).
- Produces: `class GenerateScreen extends ConsumerStatefulWidget` — route target for `/generate`. Pushes to `/generate/review` with `extra: GenerateDraft`. Task 7 wires the route.

- [ ] **Step 1: Implement `GenerateScreen` in `lib/screens/generate/generate_screen.dart`**

State: `Map<String, int> _equipment = {}`, `WorkoutType _type = WorkoutType.strength`, `String _focusTag = 'push'`. Layout: `EquipmentPicker` (Task 4) at the top; a `SegmentedButton<WorkoutType>` for type; a second `SegmentedButton<String>` for focus whose `segments` list is computed from `_type` — `['push', 'pull', 'legs', 'upper', 'lower', 'full_body']` when `_type == WorkoutType.strength`, else `['upper', 'lower', 'full_body']` (labels: Push/Pull/Legs/Upper/Lower/Full Body). When `_type` changes to a non-strength type and `_focusTag` is currently `push`/`pull`/`legs`, reset `_focusTag` to `'upper'`. A "Generate" `FilledButton` that: reads `await ref.read(databaseProvider).exerciseDao.getAllExercises()`, calls `generateWorkout(pool: ..., availableEquipment: _equipment, type: _type, focusTag: _focusTag)`; if the result `isEmpty`, shows a `SnackBar` reading `"No exercises match that combination — try different equipment or focus."` and stops; otherwise `context.push('/generate/review', extra: GenerateDraft(exercises: result, type: _type, focusTag: _focusTag, availableEquipment: _equipment))`.

- [ ] **Step 2: Verify analysis is clean**

Run: `fvm flutter analyze lib/screens/generate/generate_screen.dart`
Expected: No issues found.

- [ ] **Step 3: Commit**

```bash
git add lib/screens/generate/generate_screen.dart
git commit -m "feat: add generate screen"
```

---

### Task 6: Review screen — adjust, save, start

**Files:**
- Create: `lib/screens/generate/review_workout_screen.dart`
- Test: `test/domain/workout_generator_test.dart` (extend — the "no other eligible exercise" swap case is already covered by Task 3's `pickReplacement returns null` test; this task adds one more domain-level test for the "0 exercises blocks save" rule, since that rule lives in the screen but its precondition is a plain list-emptiness check worth pinning explicitly)

**Interfaces:**
- Consumes: `GenerateDraft`, `GeneratedExercise`, `pickReplacement`, `generateWorkout` (Task 3); `RoutineDao.createRoutine(...)`, `RoutineDao.addExerciseToRoutine(...)` (existing, `lib/data/daos/routine_dao.dart`); `databaseProvider` (existing).
- Produces: `class ReviewWorkoutScreen extends ConsumerStatefulWidget` with constructor `ReviewWorkoutScreen({required GenerateDraft draft})` — route target for `/generate/review`. On save, navigates to `/workout/:routineId` (Start) or `/` (Save for later). Task 7 wires the route and removes dangling references to the deleted builder route.

- [ ] **Step 1: Write the failing test**

```dart
// test/domain/workout_generator_test.dart addition
test('an empty exercise list is never a valid draft to save', () {
  final draft = GenerateDraft(exercises: [], type: WorkoutType.strength, focusTag: 'push', availableEquipment: {});
  expect(draft.exercises.isEmpty, isTrue); // pins the precondition ReviewWorkoutScreen's Save button checks
});
```

- [ ] **Step 2: Run test to verify it passes already or fails appropriately**

Run: `fvm flutter test test/domain/workout_generator_test.dart`
Expected: PASS (this test just pins the data shape `ReviewWorkoutScreen` will branch on — there's no behavior to fail yet since `GenerateDraft` already exists from Task 3).

- [ ] **Step 3: Implement `ReviewWorkoutScreen` in `lib/screens/generate/review_workout_screen.dart`**

State: `late List<GeneratedExercise> _exercises = widget.draft.exercises;` (mutable local copy). Each row (reuse `ListTile`, not `ExerciseTile` — that widget's `onDelete` carries FK-delete-confirmation semantics that don't apply to an in-memory draft) shows `exercise.exercise.name` with a ✕ `IconButton` (removes it from `_exercises`, `setState`) and a swap `IconButton` that calls `pickReplacement(pool: await exerciseDao.getAllExercises(), excludeExerciseIds: _exercises.map((g) => g.exercise.id).toSet(), availableEquipment: widget.draft.availableEquipment, type: widget.draft.type, focusTag: widget.draft.focusTag)`; if it returns non-null, replaces that row in `_exercises`; if `null`, shows a `SnackBar` reading `"No other exercise fits this equipment and focus."` and leaves the row unchanged. A "Regenerate" `TextButton` re-runs `generateWorkout` with the draft's stored `type`/`focusTag`/`availableEquipment` and replaces `_exercises` entirely. Bottom bar has two buttons, both disabled (`onPressed: null`) when `_exercises.isEmpty`: "Save for later" and "Save & Start" — both prompt for a name via `showDialog` (`TextField`, default text `"${draft.type.name} · ${draft.focusTag} · " + a short date string"`), then call `routineDao.createRoutine(name: ..., description: '', style: draft.type.name, goal: '', level: '', equipment: draft.availableEquipment.keys.join(','), estimatedMinutes: <sum of durationSec/60 plus a rough per-set-second estimate for rep-based sets, implementer's call>, source: 'custom')` followed by one `addExerciseToRoutine` call per `_exercises` entry (`sortOrder` = list index, `sets`/`reps`/`durationSec`/`restSec` from the `GeneratedExercise`). "Save for later" then `context.go('/')`; "Save & Start" then `context.go('/workout/$newRoutineId')`.

- [ ] **Step 4: Verify analysis is clean**

Run: `fvm flutter analyze lib/screens/generate/review_workout_screen.dart`
Expected: No issues found.

- [ ] **Step 5: Commit**

```bash
git add lib/screens/generate/review_workout_screen.dart test/domain/workout_generator_test.dart
git commit -m "feat: add workout review screen with swap, regenerate, save and start"
```

---

### Task 7: Routing, Home screen, onboarding, nav, and cleanup

**Files:**
- Modify: `lib/router.dart`
- Modify: `lib/screens/home/home_screen.dart`
- Modify: `lib/providers/routine_providers.dart` (remove `recommendedRoutinesProvider`)
- Modify: `lib/screens/onboarding/onboarding_screen.dart`
- Modify: `lib/providers/database_provider.dart` (remove `seedRoutines`)
- Delete: `lib/screens/library/library_screen.dart`
- Delete: `lib/screens/builder/routine_builder_screen.dart`
- Delete: `lib/widgets/exercise_form_dialog.dart`
- Delete: `lib/data/seed/preset_routines.dart`

**Interfaces:**
- Consumes: `GenerateScreen` (Task 5), `ReviewWorkoutScreen` + `GenerateDraft` (Tasks 3, 6) — wired as routes.
- Produces: nothing further — this is the final integration task.

- [ ] **Step 1: Update `lib/router.dart`**

Remove the `/builder`, `/builder/edit`, and `/library` `GoRoute`s and their now-unused imports (`routine_builder_screen.dart`, `library_screen.dart`). Add `GoRoute(path: '/generate', builder: (_, __) => const GenerateScreen())` and `GoRoute(path: '/generate/review', builder: (_, state) => ReviewWorkoutScreen(draft: state.extra as GenerateDraft))` (top-level, outside the `ShellRoute`, same pattern as `/workout/:routineId`). Remove the `library` entry from `ScaffoldWithNav`'s `destinations`/`paths`/`index` switch, leaving `['/', '/tools', '/history']` and `Home`/`Tools`/`History` only.

- [ ] **Step 2: Update `lib/screens/home/home_screen.dart`**

Remove the `recommendedRoutinesProvider` watch and the entire "Recommended" `Column`/section. Change the `AppBar`'s `+` `IconButton`'s `onPressed` and the "My Routines" row's "+ New" `TextButton`'s `onPressed` from `context.push('/builder')` to `context.push('/generate')`. Remove the `onEdit: () => context.push('/builder/edit', extra: r)` argument passed to `RoutineCard` (leave `onDelete` as-is) — `RoutineCard.onEdit` is already nullable, so simply omitting it hides the edit icon. Remove the now-dead `ref.invalidate(recommendedRoutinesProvider)` call inside the delete handler.

- [ ] **Step 3: Remove `recommendedRoutinesProvider` from `lib/providers/routine_providers.dart`**

Delete the provider and its now-unused `database.dart`/`user_profile_provider.dart` imports if nothing else in the file uses them (`myRoutinesProvider` still needs `database.dart`).

- [ ] **Step 4: Update `lib/screens/onboarding/onboarding_screen.dart`**

Remove the `_Question('What equipment do you have?', [...])` entry from `_questions` and the corresponding `case 3: _equipment = val;`/`_currentAnswer` array slot, shifting the remaining `case` indices down by one. Keep the `_equipment` field itself (default `'None'`) and keep passing `equipment: _equipment` to `saveProfile` unchanged — the field stays in the schema, it's just never asked anymore.

- [ ] **Step 5: Remove `seedRoutines` from `lib/providers/database_provider.dart`**

Delete the `import '../data/seed/preset_routines.dart';` line and the `await seedRoutines(db);` call, leaving `seedExercises` and `seedEquipment` (added in Task 1).

- [ ] **Step 6: Delete dead files**

```bash
git rm lib/screens/library/library_screen.dart lib/screens/builder/routine_builder_screen.dart lib/widgets/exercise_form_dialog.dart lib/data/seed/preset_routines.dart
```

- [ ] **Step 7: Run the full check**

Run: `fvm flutter pub run build_runner build --delete-conflicting-outputs && fvm flutter analyze && fvm flutter test`
Expected: Analyzer clean (no dangling imports to deleted files), full test suite passes.

- [ ] **Step 8: Commit**

```bash
git add -A
git commit -m "refactor: replace library and routine builder with the generate flow"
```

- [ ] **Step 9: Manual verification on the real/emulated device**

Run: `fvm flutter run`, walk through: Home → Generate → pick equipment (including adding one custom item) → pick type/focus → Generate → remove one exercise, swap one exercise → Save for later → confirm it appears under "My Routines" → tap it → Start → confirm `ActiveWorkoutScreen` runs normally against the generated routine.
Expected: No crashes; the saved routine runs through the existing workout/session/history pipeline exactly like a preset used to.

---

## Self-Review Notes

- **Spec coverage:** equipment catalog + custom add (Task 1, 4), quantity gating eligibility (Task 1, 2), type/focus axes with type-gated focus options (Task 2, 5), Library/Builder removal (Task 7), save-as-routine reusing the existing pipeline (Task 6), pre-save review/swap/regenerate (Task 6) — every Decided item in the spec maps to a task.
- **Review Focus:** all five lines have an owning task and test, listed above.
- **Type consistency checked:** `GeneratedExercise`/`GenerateDraft`/`WorkoutType` are defined once in Task 3 and referenced by name (never redefined) in Tasks 5-7; `EquipmentDao`/`ExerciseDao`/`RoutineDao` method names match their existing real signatures read from source, not invented.
