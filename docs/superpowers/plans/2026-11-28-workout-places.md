# Workout Places Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Save several workout places, each with its own equipment, and pick one per workout.

**Architecture:** A new Drift `places` table holds a name and the existing `OwnedEquipment` JSON per place. Routines get a nullable `place_id`. Every reader of `user_profile.equipment` moves to `PlaceDao`.

**Tech Stack:** Flutter, Riverpod, Drift, go_router. No new packages.

**Spec:** `/mnt/d/AI_setup/vaults/Projects_Vault/projects/mobile-apps/workout-app/plan.md`, section "Workout places (2026-11-28)".

## Global Constraints

- Branch `feat/workout-places`. Flutter is `~/fvm/versions/stable/bin/flutter` (called `flutter` below).
- Schema v4 -> v5. No new packages. `user_profile.equipment` stays; after this change only the migration reads it.
- Installs over the existing app: no data loss.
- Place names: trimmed, 1-30 characters, unique ignoring case. The only remaining place cannot be deleted.
- Labels: "Manage places", "Showing: <place>". The first place is "Home".
- One lb/kg setting for all places. Custom equipment names stay shared.
- After changing tables or DAOs: `flutter pub run build_runner build --delete-conflicting-outputs`.
- Run `/verify` before each commit. End commit messages with the session attribution lines.

## Review Focus

- Upgrade with old profile text (`None`, `Dumbbells`, empty, broken JSON): empty Home, no crash (Task 1).
- Upgrade of a kg user with dumbbell weights: weights and unit unchanged (Task 1).
- Duplicate name by case or spaces (` home `) is refused; re-casing a place's own name is allowed (Task 2).
- Equipment edited in Places while New workout is open: new equipment shows, edited blocks survive (Task 4).
- Repeating a Gym workout after picking Home: Gym dumbbell weights (Task 5).

## File Structure

| File | Responsibility |
|---|---|
| `lib/data/tables/places_table.dart` (new) | table |
| `lib/data/daos/place_dao.dart` (new) | all place rules: names, current, delete, unit sync |
| `lib/providers/place_providers.dart` (new) | places and current place streams |
| `lib/screens/places/places_screen.dart` (new) | list, add, delete |
| `lib/screens/places/place_editor_screen.dart` (new) | rename, edit equipment |

---

### Task 1: Schema v5 and migration

**Files:**
- Create: `lib/data/tables/places_table.dart`, `test/data/migration_v5_test.dart`, `test/support/old_schema.dart`
- Modify: `lib/data/database.dart`, `lib/data/tables/routines_table.dart`, `lib/data/daos/routine_dao.dart`, `test/data/migration_v4_test.dart`, `test/data/routine_dao_test.dart`

**Interfaces:**
- Produces: `PlacesTable` (`places`): `id` autoincrement, `name` text, `equipment` text, `lastUsed` int default 0 (a counter, not a time: Drift stores times in whole seconds, which would tie). Row class `PlacesTableData`.
- Produces: `RoutinesTable.placeId`: `integer().nullable().references(PlacesTable, #id, onDelete: KeyAction.setNull)()`.
- Produces: `createRoutine(..., int? placeId)`; `duplicateRoutine` copies `placeId`.

- [ ] **Step 1: Write the old-schema helper.** `Future<void> downgradeToV4(AppDatabase db)`: with `PRAGMA foreign_keys = OFF`, read the `routines` SQL from `sqlite_master`, remove the `place_id` column definition, create `routines_v4` from it, copy every other column, drop `routines`, rename, `DROP TABLE places`, `PRAGMA user_version = 4`. (`DROP COLUMN` does not work on a foreign-key column.) The v3 test calls it, then drops `assessments` and sets version 3.

- [ ] **Step 2: Write the failing migration tests** (same file-database pattern as `migration_v4_test.dart`). Each: build, `saveProfile(equipment: ...)`, create one `custom` and one `assessment` routine plus a completed session with a set, `downgradeToV4`, close, reopen.

```dart
test('v4 -> v5 turns profile equipment into Home and keeps weights and unit', () async {
  // equipment: '{"Dumbbells":{"10.0":2},"Yoga Mat":1,"_unit":"kg"}'
  final home = (await db.select(db.placesTable).get()).single;
  expect(home.name, 'Home');
  final owned = OwnedEquipment.decode(home.equipment);
  expect(owned.dumbbellsKg, {10.0: 2});
  expect(owned.counts, {'Yoga Mat': 1});
  expect(owned.unit, WeightUnit.kg);
  expect((await db.routineDao.getRoutineById(customId))!.placeId, home.id);
  expect((await db.routineDao.getRoutineById(assessmentId))!.placeId, isNull);
  // session and its set are unchanged
});

for (final raw in ['', 'None', 'Dumbbells', '{broken']) {
  test('unreadable equipment "$raw" gives an empty Home', () async {
    expect(OwnedEquipment.decode(home.equipment).eligibilityCounts, isEmpty);
  });
}
// also: a v4 database with no profile row still upgrades and has one empty Home.
```

In `routine_dao_test.dart`: `duplicateRoutine` keeps `placeId`; deleting the place row sets the routine's `placeId` to null.

- [ ] **Step 3:** Run `flutter test test/data/migration_v5_test.dart`. Expected: FAIL to compile (`placesTable` undefined).
- [ ] **Step 4: Implement.** `schemaVersion => 5`. Add `if (from < 5)` after the older blocks: `createTable(placesTable)`, `addColumn(routinesTable, routinesTable.placeId)`, insert "Home" with `OwnedEquipment.decode(raw).encode()` where `raw` comes from `customSelect('SELECT equipment FROM user_profile LIMIT 1')` (no row: `''`), then set `place_id` on routines whose `source <> 'assessment'`. Run build_runner.
- [ ] **Step 5:** Run `flutter test test/data`. Expected: PASS, including `migration_v4_test.dart`.
- [ ] **Step 6: Commit** `feat: places table and v5 migration`.

### Task 2: PlaceDao and providers

**Files:**
- Create: `lib/data/daos/place_dao.dart`, `lib/providers/place_providers.dart`, `test/data/place_dao_test.dart`
- Modify: `lib/data/database.dart` (register DAO)

**Interfaces (produces, on `db.placeDao`):**
- `Stream<List<PlacesTableData>> watchPlaces()` / `Future<List<PlacesTableData>> getPlaces()`, ordered by id.
- `PlacesTableData? currentOf(List<PlacesTableData> places)` (top-level function): highest `lastUsed`, tie goes to lowest id, empty gives null.
- `Future<PlacesTableData?> placeFor(int? id)`: that place, else the current one.
- `Future<int> createPlace(String name)`: empty equipment, inherits the unit.
- `Future<void> renamePlace(int id, String name)`
- `Future<void> updateEquipment(int id, OwnedEquipment owned)`: saves, then writes `owned.unit` into every other place, in one transaction. This is the single lb/kg setting; no extra storage.
- `Future<void> markUsed(int id)`: `lastUsed = max + 1`.
- `Future<bool> deletePlace(int id)`: false and no change if it is the only place.
- `Future<void> saveHome(OwnedEquipment owned)`: no places: insert "Home"; otherwise update the one named Home ignoring case, else the lowest id. Never adds a second.
- `class PlaceNameError implements Exception { final String message; }` thrown by create and rename. Messages: "Enter a name", "Use 30 characters or fewer", "You already have a place with that name".
- Providers: `placesProvider` (`StreamProvider<List<PlacesTableData>>`), `currentPlaceProvider` (`Provider<AsyncValue<PlacesTableData?>>`, `whenData(currentOf)`).

- [ ] **Step 1: Write failing tests**, in memory database:

```dart
test('names are trimmed, 1-30 and unique ignoring case', () async {
  final gym = await dao.createPlace('  Gym ');
  expect((await dao.placeFor(gym))!.name, 'Gym');
  for (final bad in ['', '   ', 'a' * 31, 'gym', ' GYM ']) {
    await expectLater(dao.createPlace(bad), throwsA(isA<PlaceNameError>()));
  }
  await dao.renamePlace(gym, 'GYM'); // own name, new case
});
test('the only place cannot be deleted', () async { /* false, still 1 row */ });
test('current follows markUsed and falls back after delete', () async {
  // Home, Gym, Park; use Gym, then Park -> Park; delete Park -> Gym
});
test('placeFor falls back to current for null or a deleted id', () async {});
test('changing the unit applies to every place, equipment stays separate', () async {});
test('a new place inherits the unit and starts empty', () async {});
test('saveHome twice leaves exactly one Home; it updates a migrated one', () async {});
```

- [ ] **Step 2:** Run `flutter test test/data/place_dao_test.dart`. Expected: FAIL (no `placeDao`).
- [ ] **Step 3:** Implement both files; run build_runner.
- [ ] **Step 4:** Rerun. Expected: PASS.
- [ ] **Step 5: Commit** `feat: place DAO and providers`.

### Task 3: Places screens, routes, onboarding

**Files:**
- Create: `lib/screens/places/places_screen.dart`, `lib/screens/places/place_editor_screen.dart`, `test/screens/places_screen_test.dart`
- Modify: `lib/router.dart`, `lib/screens/onboarding/onboarding_screen.dart`

**Interfaces:**
- Consumes: Task 2.
- Produces: routes `/places` (`PlacesScreen`) and `/places/:id` (`PlaceEditorScreen({required int placeId})`).

Behavior: list rows show name and equipment summary ("Bodyweight only" when empty); tap opens the editor. "Add place" asks for a name, creates, opens the editor. Delete asks "Delete <name>?" with Cancel / Delete; the delete button is disabled when only one place exists. Name errors show `PlaceNameError.message`. The editor shows `EquipmentPicker` keyed by place id, saves on every change via `updateEquipment`, and has a rename action. A missing id shows "Place not found". Database failures are logged with `debugPrint` and shown in a snackbar.

Onboarding: first run calls `saveHome(_equipment)` before `saveProfile` (so the redirect never sees a profile without a place). Editing: no equipment step; `saveProfile` passes the old `p.equipment` through; the "Equipment" app bar button pushes `/places`.

- [ ] **Step 1: Write failing widget tests** (pattern: `pumpScreen`/`settle` from `test/support/screen_harness.dart`, with a router that has both routes): add "Gym" creates it and opens the editor; adding "home" shows the duplicate message and adds nothing; ticking "Yoga Mat" in the editor is saved to that place only; rename updates the list; Cancel on delete keeps the place, Delete removes it; delete is disabled with one place; finishing onboarding leaves exactly one "Home" with the ticked equipment; edit profile has 5 steps and no "What equipment do you have?".
- [ ] **Step 2:** Run the file. Expected: FAIL (screens undefined).
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run the file. Expected: PASS.
- [ ] **Step 5: Commit** `feat: places screens and onboarding Home`.

### Task 4: New workout picks a place

**Files:**
- Modify: `lib/screens/generate/generate_screen.dart`, `lib/screens/generate/review_workout_screen.dart`, `lib/domain/session_generator.dart` (`GenerateDraft`), `test/screens/generate_screen_test.dart`

**Interfaces:**
- Consumes: `placesProvider`, `currentOf`, `markUsed`, `createRoutine(placeId:)`, route `/places`.
- Produces: `GenerateDraft.placeId` (`final int? placeId;`).

Behavior: a wrapping row of `ChoiceChip`s, one per place, current selected, plus a "Manage places" button that pushes `/places`. Tapping a chip calls `markUsed`. `_FormulaEditor` takes the current place; in `didUpdateWidget`, when its id or equipment text changed, reset `_equipment` from it (this also drops one-session tweaks). Key `EquipmentPicker` by `'${place.id}:${place.equipment}'`, because it reads `initial` only once. Blocks and duration are not touched. The review screen passes `draft.placeId` to `createRoutine`.

- [ ] **Step 1: Write failing tests** (places come from the real in-memory db): last used place is preselected; tapping "Gym" changes the equipment subtitle and makes it current; a tweaked block count survives the switch; a session-only tick is gone after switching away and back and the place row is unchanged; `updateEquipment` on the current place while the screen is open updates the subtitle and keeps blocks; saving from review stores the picked `placeId`.
- [ ] **Step 2:** Run the file. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run the file. Expected: PASS.
- [ ] **Step 5: Commit** `feat: pick a place for each workout`.

### Task 5: Workout, Library and Practice use places

**Files:**
- Modify: `lib/screens/workout/active_workout_screen.dart`, `lib/screens/library/library_screen.dart`, `lib/screens/library/practice_screen.dart`, `test/screens/active_workout_screen_test.dart`, `test/screens/practice_screen_test.dart`, `test/screens/render_matrix_test.dart`

**Interfaces:** Consumes `placeFor`, `currentPlaceProvider`.

Behavior: the workout screen replaces the profile read with `placeFor(_routine?.placeId)`, keeping the same try/catch. Library and Practice use the current place (none: empty equipment). Library shows "Showing: <place>" while "Only what I can do" is on; Practice shows it with the weight advice. Library waits for the place to load, as it waits for the profile today.

- [ ] **Step 1: Write failing tests.** Change the test setup that passes equipment through `saveProfile` to `saveHome`. Add: a routine linked to Gym suggests Gym's weight after `markUsed(home)`; a routine whose place was deleted uses the current place; Library hides a dumbbell exercise for an empty current place, shows it after `markUsed(gym)`, and the label names the place; Practice advice names the current place's lightest suitable dumbbell.
- [ ] **Step 2:** Run those files. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run them. Expected: PASS.
- [ ] **Step 5:** Run `grep -rnE "(profile|p)\??\.equipment" lib`. Expected: only the pass-through in `onboarding_screen.dart`.
- [ ] **Step 6: Commit** `feat: workouts, library and practice follow places`.

### Task 6: Layout, full check, APK

**Files:** Modify: `test/screens/render_matrix_test.dart`

- [ ] **Step 1:** Add `kScreenMatrix` and `kShortScreenMatrix` cases for Places, the editor, and New workout with four places including a 30-character name, with screenshots.
- [ ] **Step 2:** Run `flutter test`. Expected: all pass. Look at the new PNGs in `build/screens/`.
- [ ] **Step 3:** Run `flutter analyze`. Expected: no new issues beyond the 8 present before this work.
- [ ] **Step 4:** Run `graphify update .`, then commit `test: places layouts`.
- [ ] **Step 5:** Build `flutter build apk --release --split-per-abi`. Update vault `tasks.md`, `decisions.md` and `plan.md` status. Phone check by Sergi, installing over the current app: Home has the old equipment, history is intact, an old saved workout suggests the same weights.
