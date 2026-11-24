# Dumbbell Weights and Starting-Level Assessment Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Let the app know which dumbbell weights (pairs and singles) the user owns and tell them which one to grab in a workout, then add a bodyweight "Find your starting level" assessment that seeds the six stats, plus rep ranges in workouts.

**Architecture:** Owned equipment keeps living in the profile's equipment text, extended so Dumbbells hold weight -> count (stored in kilograms, lb/kg is display only). A pure suggestion function picks the dumbbell; the workout screen shows it. A new additive `assessments` table (schema v4) records ladder attempts; a pure ladder function decides the next level; the stat engine adds a decaying starting prior and excludes assessment sessions' own sets so stats read about the starting level, not double.

**Tech Stack:** Flutter (via `~/fvm/default/bin/flutter`, written `flutter` below), Riverpod 3, Drift 2.x, go_router, flutter_test.

**Spec:** Projects Vault `projects/mobile-apps/workout-app/plan.md`, section "Dumbbell weights and starting-level assessment", including "Calls made after the builder check". Look reference: `docs/design/cyber-stats-mockup.html`; app styling is Hazard Amber (`AppPalette`, `CyberPanel`, `HazardBanner`, `AppTheme.mono`).

## Global Constraints

- Tasks 1-6 make **no schema change**; Task 7 takes the schema to **v4, additive only** (one new table `assessments`, no change to existing tables) with a migration that keeps existing rows. No new pub packages.
- Owned dumbbell weights are stored in **kilograms** (rounded to 2 decimals as map keys); the lb/kg setting only changes display, rounded to the nearest 0.5. Logged `session_sets.weightKg` stays kilograms. Matching a logged weight to an owned weight uses a tolerance of 0.25 kg.
- Old profile equipment text (`{"Dumbbells": 2}`, `"None"`, malformed text) must still decode: an integer Dumbbells value means "weights unknown": eligible by the old count rule, never a weight suggestion.
- Dumbbell suggestion: eligible weights have count >= the exercise's `requiredQty`; first time ever = lightest eligible; otherwise the last-used weight if still owned and eligible; one owned-weight step heavier only if every set last time reached target reps + 2; never an unowned weight; none eligible -> no suggestion ("Choose a weight").
- Ladder: 5 levels; rating 1-5 ("too easy" ... "barely finished"); 1-2 -> next level up, 3 -> settle here, 4-5 -> next level down; never revisit a level; settle at the highest level rated 3 or easier; abandoning a level records nothing. Starting stat per level: 1->10, 2->22, 3->35, 4->48, 5->60, shared by all six stats.
- Assessment routines are marked `style = 'assessment'` and `source = 'assessment'` (no schema change); they are excluded from the Home saved-routines list and their sets are excluded from stats (the prior replaces them); History still shows their sessions.
- Rep range = target reps -2 to +2 (never below 1); hold exercises keep a single duration.
- Colors only via `AppPalette`/theme roles (the stray-color guard test enforces it); no whole-file `dart format`; all existing tests (456 at last count) pass; `flutter analyze` stays at its 8-info baseline; every screen added or changed gets render-matrix tests (`kScreenMatrix` + `kShortScreenMatrix`, state-reached assertions, `takeException` null).
- Commit messages are plain conventional messages **without** `Co-Authored-By` or `Claude-Session` trailer lines (the user's rules forbid them). Work on a branch `feat/dumbbells-assessment` cut from `main`. Do not push.

## Review Focus

1. Old-format and malformed profile equipment decodes without crashing and without inventing weights (Task 1).
2. A tired user must never be told to use a dumbbell they do not own, a pair when they own one, or a weight more than one step above their last completed one; a lb/kg switch must not make owned weights look unowned (Tasks 1, 4, 5).
3. A user who owns only 25 lb and 35 lb singles still gets only one-sided dumbbell exercises, and a user with no dumbbell weights entered still gets old-style behavior (Tasks 3, 4).
4. The ladder terminates for every rating sequence and an abandoned assessment leaves no rating and offers the same level again (Tasks 8, 11).
5. Upgrade from a v3 database keeps sessions, sets, profile and exercises (Task 7).
6. A user with no assessment sees unchanged stats; a settled assessment reads about the starting value, then decays (Task 10).

## File Structure

- `lib/domain/weight_units.dart`, `lib/domain/owned_equipment.dart`: units and the equipment codec/model.
- `lib/domain/dumbbell_suggestion.dart`: pure suggestion and instruction text.
- `lib/domain/assessment_ladder.dart`, `lib/domain/assessment_workout.dart`: ladder rules, level contents.
- `lib/data/tables/assessments_table.dart`, `lib/data/daos/assessment_dao.dart`: the v4 table and DAO.
- `lib/providers/assessment_providers.dart`: `assessmentStateProvider`.
- `lib/widgets/dumbbell_prompt.dart`, `lib/widgets/starting_level_card.dart`, `lib/screens/assessment/assessment_rating_screen.dart`.

---

### Task 1: Units and owned-equipment model

**Files:**
- Create: `lib/domain/weight_units.dart`, `lib/domain/owned_equipment.dart`, `test/domain/weight_units_test.dart`, `test/domain/owned_equipment_test.dart`
- Modify: `lib/domain/profile_equipment.dart` (thin wrappers)

**Interfaces:**
- Produces: `enum WeightUnit { lb, kg }`; `const double kKgPerLb = 0.45359237`; `double toKg(double value, WeightUnit unit)`; `double fromKg(double kg, WeightUnit unit)`; `String formatWeight(double kg, WeightUnit unit)` (nearest 0.5, no trailing `.0`, e.g. `25 lb`, `11.5 kg`); `double weightKey(double kg)` (rounds to 2 decimals); `class OwnedEquipment { const OwnedEquipment({Map<String,int> counts = const {}, Map<double,int> dumbbellsKg = const {}, WeightUnit unit = WeightUnit.lb}); final Map<String,int> counts; final Map<double,int> dumbbellsKg; final WeightUnit unit; Map<String,int> get eligibilityCounts; bool get hasDumbbellWeights; OwnedEquipment copyWith({...}); String encode(); factory OwnedEquipment.decode(String raw); }`. `eligibilityCounts` = `counts` plus `'Dumbbells'` = the largest count at any one weight when weights exist (legacy integer stays in `counts`). Stored JSON shape: `{"Dumbbells": {"4.54": 2, "11.34": 1}, "Yoga Mat": 1, "_unit": "lb"}`; unit defaults to lb when missing.
- `decodeEquipment(raw)` now returns `OwnedEquipment.decode(raw).eligibilityCounts`; `encodeEquipment(Map<String,int>)` keeps its current behavior.

- [ ] **Step 1: Write failing tests.** `weight_units_test.dart`: `formatWeight(toKg(10, lb), lb) == '10 lb'`, `25 lb` and `35 lb` round-trip, `formatWeight(11.3, kg) == '11.5 kg'`, `fromKg(toKg(22.5, kg), kg) == 22.5`. `owned_equipment_test.dart`: decode of `'{"Dumbbells":2}'` gives `counts == {'Dumbbells': 2}`, no weights, `eligibilityCounts['Dumbbells'] == 2`; the 10x2/25x1/35x1 case gives `eligibilityCounts['Dumbbells'] == 2` and `hasDumbbellWeights`; only singles gives 1; encode/decode round-trips including unit; `'None'`, `''`, `'garbage'`, `'[]'` and a Dumbbells value of `"abc"` all decode to empty without throwing; non-positive or non-integer counts are dropped; `_unit` is never treated as equipment.
- [ ] **Step 2: Run to see them fail** (`flutter test test/domain/weight_units_test.dart test/domain/owned_equipment_test.dart`).
- [ ] **Step 3: Implement** both files to the signatures above and rewire `profile_equipment.dart`. Existing tests in `test/domain/profile_equipment_test.dart` must still pass unchanged.
- [ ] **Step 4: Run the new tests, the existing equipment tests and `flutter analyze`.** Expected: pass, analyze at baseline.
- [ ] **Step 5: Commit** (`feat: owned equipment model with dumbbell weights and units`).

### Task 2: One-sided dumbbell exercises

**Files:**
- Modify: `lib/data/seed/exercises/strength_exercises.dart`, `lib/data/seed/exercises/core_exercises.dart` (only if a core move is added), `test/data/exercise_library_test.dart`

- [ ] **Step 1: Write the failing test** in `exercise_library_test.dart`: at least 6 exercises with `equipment == 'dumbbells'` and `requiredQty == 1` exist (Dumbbell Row is the only one today); each has role strength or core, a non-empty `instructions`, and a name unique across the library; the existing coverage tests and the stat-mapping coverage test (`test/domain/stat_mapping_test.dart`) still pass.
- [ ] **Step 2: Run; expect failure** (only 1 exists).
- [ ] **Step 3: Add about six `presetExercise(...)` rows** with `requiredQty: 1` (default) and real muscle tags: goblet squat, single-arm overhead press, one-arm curl, single-arm floor press, single-leg Romanian deadlift (one dumbbell), suitcase carry or side bend. Spread across PUSH, PULL and LEGS tags; set `tier` (beginner/intermediate) sensibly and `progressesTo` where a natural harder variant exists. `seedExercises` is an idempotent upsert by name, so existing installs receive them.
- [ ] **Step 4: Run `flutter test test/data test/domain` and `flutter analyze`.** Expected: pass.
- [ ] **Step 5: Commit** (`feat: add one-sided dumbbell exercises`).

### Task 3: Picker with dumbbell weights, unit toggle, profile wiring

**Files:**
- Modify: `lib/widgets/equipment_picker.dart`, `lib/screens/onboarding/onboarding_screen.dart`, `lib/screens/generate/generate_screen.dart`, `test/screens/render_matrix_test.dart`
- Test: `test/widgets/equipment_picker_test.dart` (create), existing generate and onboarding tests

**Interfaces:**
- Consumes: `OwnedEquipment`, `WeightUnit`, `toKg`, `fromKg`, `formatWeight`, `weightKey`.
- Produces: `EquipmentPicker({Key? key, required OwnedEquipment initial, required ValueChanged<OwnedEquipment> onChanged})` replacing `initialSelection: Map<String,int>`. The Dumbbells row, when ticked, expands to a list of owned weights with count steppers (1-4), a delete control per weight, "+ Add weight" (dialog: number field in the current unit, validates positive and finite, rejects duplicates by `weightKey`), and an lb/kg `SegmentedButton`. Other equipment rows keep their quantity stepper. Onboarding and Generate hold an `OwnedEquipment`, persist `owned.encode()` to the profile, and pass `owned.eligibilityCounts` wherever a `Map<String,int>` of available equipment was used.

- [ ] **Step 1: Write failing tests** in `equipment_picker_test.dart`: ticking Dumbbells shows "+ Add weight"; adding 10 then incrementing to x2, adding 25 and 35 produces `onChanged` with `dumbbellsKg == {4.54: 2, 11.34: 1, 15.88: 1}`; deleting a weight removes it; adding a duplicate or `0`/`abc`/`NaN`/negative is rejected with a message; toggling lb -> kg relabels display (10 lb shows as `4.5 kg`) without changing stored kilograms; a legacy profile (`{"Dumbbells":2}`) opens ticked with no weights and a prompt to add weights. Add matrix tests (picker with weights, long custom name, legacy state) at `kScreenMatrix` + `kShortScreenMatrix`.
- [ ] **Step 2: Run; expect failures.**
- [ ] **Step 3: Implement** the picker changes and rewire onboarding (`_equipment` becomes `OwnedEquipment`, decoded with `OwnedEquipment.decode(p.equipment)`, saved with `encode()`) and Generate (`_equipment` likewise; the generator input is `eligibilityCounts`). Keep the `CheckboxListTile` stepper-under-name layout so long names do not wrap one word per line.
- [ ] **Step 4: Run the full suite and `flutter analyze`.** Expected: all pass, analyze at baseline.
- [ ] **Step 5: Commit** (`feat: dumbbell weights in the equipment picker`).

### Task 4: Dumbbell suggestion logic and last-session query

**Files:**
- Create: `lib/domain/dumbbell_suggestion.dart`, `test/domain/dumbbell_suggestion_test.dart`
- Modify: `lib/data/daos/session_dao.dart`, `test/data/session_dao_test.dart`

**Interfaces:**
- Consumes: `OwnedEquipment.dumbbellsKg`, `WeightUnit`, `formatWeight`.
- Produces:
  - `class DumbbellSuggestion { const DumbbellSuggestion({required double weightKg, required bool isPair}); }`
  - `DumbbellSuggestion? suggestDumbbell({required Map<double,int> ownedKg, required int requiredQty, double? lastWeightKg, bool lastReachedTop = false})`
  - `String dumbbellInstruction(DumbbellSuggestion s, WeightUnit unit)` returning `'USE THE 25 lb'` for a single and `'USE THE 10 lb PAIR'` for a pair (pair when `requiredQty >= 2`).
  - `bool reachedTop(List<int?> setReps, int? targetReps)` (false when `targetReps` is null or any set is null; true when every set >= target + 2).
  - `Future<({List<SessionSetsTableData> sets, int? targetReps})?> SessionDao.lastExerciseSets(int exerciseId, {required int excludeSessionId})`: sets of the newest completed session that logged the exercise, plus the target reps from `routine_exercises` (matched by that session's `routineId` and the exercise), null when absent.

- [ ] **Step 1: Write failing tests** with the owner's inventory `{4.54: 2, 11.34: 1, 15.88: 1}`: requiredQty 2 first time -> 4.54 pair; requiredQty 1 first time -> 4.54 (lightest eligible), not 11.34; requiredQty 2 with only singles -> null; last weight 4.54 not reached top -> 4.54; last 4.54 reached top for requiredQty 1 -> 11.34 (one step), never 15.88; last weight 25 lb stored as 11.3401 kg matches 11.34 within 0.25 kg tolerance; last weight no longer owned (e.g. 6.8) -> lightest eligible; unit lb/kg changes only the instruction text. DAO tests: newest completed session wins; excludes the given session; target reps read through the routine exercise; null target when the routine exercise is missing; returns null when the exercise was never done.
- [ ] **Step 2: Run; expect failures.**
- [ ] **Step 3: Implement** the pure functions and the DAO query (a join across `workout_sessions`, `session_sets` and `routine_exercises`; `completedAt` must be set).
- [ ] **Step 4: Run the full suite and `flutter analyze`.** Expected: pass, baseline.
- [ ] **Step 5: Commit** (`feat: dumbbell suggestion rule and last-session query`).

### Task 5: Workout screen dumbbell prompt and units

**Files:**
- Create: `lib/widgets/dumbbell_prompt.dart`
- Modify: `lib/screens/workout/active_workout_screen.dart`, `test/screens/active_workout_screen_test.dart`, `test/screens/render_matrix_test.dart`

**Interfaces:**
- Consumes: `suggestDumbbell`, `dumbbellInstruction`, `reachedTop`, `SessionDao.lastExerciseSets`, `OwnedEquipment.decode(profile.equipment)` (read from `userProfileProvider`), `toKg`, `fromKg`, `formatWeight`.
- Produces: `DumbbellPrompt({required String text})`, a large amber instruction panel (condensed display font, high contrast) shown above the weight field for exercises with `equipment == 'dumbbells'`; with no qualifying weight it shows "Choose a weight" and nothing else. The weight field is prefilled with the suggestion in the user's unit and labelled `Weight (lb, optional)` or `(kg, optional)`; the value typed is converted with `toKg` before `logSet`; existing validation (non-negative, finite) stays. The "Last time" card shows weights in the user's unit.

- [ ] **Step 1: Write failing tests:** with a profile owning 10 lb x2, 25 lb x1, 35 lb x1 (lb unit) a bilateral dumbbell exercise shows `USE THE 10 lb PAIR` and prefills `10`; Dumbbell Row (requiredQty 1) shows `USE THE 10 lb` first time and, after a prior session where every set hit target + 2 with 10 lb, `USE THE 25 lb`; entering `25` logs `11.34...` kg (assert within 0.01); a legacy profile (`{"Dumbbells":2}`) shows no prompt text beyond "Choose a weight" and the field stays empty; hold and bodyweight exercises show no prompt; switching the profile unit to kg changes labels and prefill but not logged kilograms; the screen never throws when `userProfileProvider` is loading or null. Matrix tests: prompt visible for a pair, a single, and "Choose a weight", at `kScreenMatrix` + `kShortScreenMatrix`.
- [ ] **Step 2: Run; expect failures.**
- [ ] **Step 3: Implement.** Compute the suggestion when entering each exercise (reuse the `_lastTime` loading pattern in `_init`), keep the controller overridable by the user, and recompute for the next exercise.
- [ ] **Step 4: Run the full suite and `flutter analyze`.** Expected: pass, baseline.
- [ ] **Step 5: Commit** (`feat: tell the user which dumbbell to use`).

### Task 6: Rep ranges

**Files:**
- Create: `lib/domain/rep_range.dart`, `test/domain/rep_range_test.dart`
- Modify: `lib/screens/workout/active_workout_screen.dart`, `lib/widgets/exercise_tile.dart` and `lib/screens/generate/review_workout_screen.dart` (wherever a target rep count is shown), related tests and matrix tests

**Interfaces:**
- Produces: `({int min, int max}) repRange(int target)` (min = max(1, target-2), max = target+2) and `String formatRepRange(int target)` (`'8-12'` with an en dash). The stepper still starts at the target; logging is unchanged (the user's actual reps are stored).

- [ ] **Step 1: Write failing tests:** `repRange(10) == (min: 8, max: 12)`, `repRange(2) == (min: 1, max: 4)`, `formatRepRange(10) == '8–12'`; the workout screen shows `Target 8–12 reps` for a 10-rep exercise and a hold exercise shows no range; review tiles show the range; the stepper's initial value is still the target.
- [ ] **Step 2: Run; expect failures.** **Step 3: Implement.** **Step 4: Run the full suite and `flutter analyze`.**
- [ ] **Step 5: Commit** (`feat: show rep ranges`).

### Task 7: Schema v4, assessments table and DAO

**Files:**
- Create: `lib/data/tables/assessments_table.dart`, `lib/data/daos/assessment_dao.dart`, `test/data/assessment_dao_test.dart`, `test/data/migration_v4_test.dart`
- Modify: `lib/data/database.dart` (register table and DAO, `schemaVersion` 4, `if (from < 4) await m.createTable(assessmentsTable);`), regenerated `database.g.dart` and `assessment_dao.g.dart` via `flutter pub run build_runner build --delete-conflicting-outputs`

**Interfaces:**
- Produces: table `assessments` (`id` auto, `level` int, `rating` int, `settled` bool, `completedAt` datetime); `AssessmentDao` with `Future<int> insertAttempt({required int level, required int rating, required bool settled, DateTime? completedAt})`, `Future<AssessmentsTableData?> latestSettled()`, `Future<List<AssessmentsTableData>> currentRun()` (attempts after the latest settled row, oldest first).

- [ ] **Step 1: Write failing tests:** DAO: `latestSettled` ignores unsettled rows and returns the newest settled; `currentRun` returns only attempts after it; empty table gives null/empty. Migration (`migration_v4_test.dart`): create a temp-file database with the current schema, drop `assessments`, set `PRAGMA user_version = 3`, insert a routine, session, set, profile and exercise rows, close, reopen with `AppDatabase` on the same file, then assert the rows survive and `assessments` exists and accepts an insert.
- [ ] **Step 2: Run; expect failures.** **Step 3: Implement** and regenerate code (commit regenerated files). **Step 4: Run the full suite and `flutter analyze`.**
- [ ] **Step 5: Commit** (`feat: assessments table (schema v4)`).

### Task 8: Ladder rules

**Files:**
- Create: `lib/domain/assessment_ladder.dart`, `test/domain/assessment_ladder_test.dart`

**Interfaces:**
- Produces: `const int kAssessmentLevels = 5;` `const Map<int,double> kStartingStat = {1: 10, 2: 22, 3: 35, 4: 48, 5: 60};` `class AssessmentAttempt { const AssessmentAttempt(this.level, this.rating); final int level; final int rating; }` `class LadderStep { const LadderStep({this.nextLevel, this.settledLevel}); final int? nextLevel; final int? settledLevel; }` (exactly one is non-null) `LadderStep nextStep(List<AssessmentAttempt> run)` (the last attempt is the latest), `int? levelToOffer(List<AssessmentAttempt> run, {int startLevel = 1})` (the level the Home card offers; first level of a fresh run is `startLevel`).

- [ ] **Step 1: Write failing tests:** rating 3 at level 2 settles at 2; 1-2 at level 2 offers 3; 4-5 at level 3 offers 2; 1-2 at level 5 settles at 5; 4-5 at level 1 settles at 1; level 2 rated 1 then level 3 rated 5 settles at 2; level 3 rated 5 then level 2 rated 4 offers 1; level 3 rated 5, level 2 rated 1 settles at 2; ratings outside 1-5 throw `ArgumentError`; an exhaustive enumeration over every rating sequence (starting at each level) always settles within 5 attempts and never offers a level already attempted.
- [ ] **Step 2: Run; expect failures.** **Step 3: Implement.** **Step 4: Run the full suite and `flutter analyze`.**
- [ ] **Step 5: Commit** (`feat: assessment ladder rules`).

### Task 9: Assessment level contents

**Files:**
- Create: `lib/domain/assessment_workout.dart`, `test/domain/assessment_workout_test.dart`
- Modify: `lib/data/seed/exercises/*.dart` (add rungs where the chains have gaps)

**Interfaces:**
- Consumes: `statWeights`, `GeneratedExercise`, `SessionRole`.
- Produces: `const Map<int, List<String>> kAssessmentMoves` (level -> six exercise names, one per stat in order PUSH, PULL, LEGS, CORE, STAM, FLEX) and `List<GeneratedExercise> assessmentWorkout(int level, List<ExercisesTableData> pool)` with fixed comfortable prescriptions (no sets to failure; level 1 uses 1 set of 6-8 reps or a 20 s hold; higher levels may grow reps and holds modestly, at most 2 sets), all `equipment == 'none'`, no jumping or high-impact moves at levels 1-2.

- [ ] **Step 1: Inventory first.** Using `progressesTo` and `tier` in `lib/data/seed/exercises/*.dart`, list the existing bodyweight rungs per stat (push-up chain, rows, squats, planks, cardio, mobility holds). Write the table of 5 levels x 6 stats in the report; wherever a rung is missing (STAM and FLEX are the likely gaps) add `presetExercise` rows so every level has a move.
- [ ] **Step 2: Write failing tests:** for every level 1-5 `kAssessmentMoves[level]` has 6 names that exist in the seeded library, are unique across the level, are all `equipment == 'none'` and `requiredQty == 1`, and the move at position i maps (via `statWeights`) mainly to the i-th stat; moves get no harder as level falls (the `tier` of each move is non-decreasing with level); `assessmentWorkout` returns six `GeneratedExercise` with sets <= 2 and reps/duration set; level outside 1-5 throws `ArgumentError`; the stat-mapping coverage and library coverage tests still pass.
- [ ] **Step 3: Run; expect failures.** **Step 4: Implement** the table and function. **Step 5: Run the full suite and `flutter analyze`.**
- [ ] **Step 6: Commit** (`feat: assessment workouts and bodyweight rungs`).

### Task 10: Starting prior in the stat engine

**Files:**
- Modify: `lib/domain/stat_engine.dart`, `lib/data/daos/session_dao.dart` (`completedSetsSince` excludes sets of sessions whose routine has `style == 'assessment'`), `lib/providers/stats_provider.dart`, `lib/screens/home/home_screen.dart` (saved-routines list filter, only if `myRoutinesProvider` does not already exclude them), tests `test/domain/stat_engine_test.dart`, `test/data/session_dao_test.dart`, `test/providers/stats_provider_test.dart`

**Interfaces:**
- Consumes: `kStartingStat`, `AssessmentDao.latestSettled()`, `kStatScale`, `kHalfLifeDays`.
- Produces: `class StartingPrior { const StartingPrior({required int level, required DateTime at}); }` and `computeStats(List<SetRecord> sets, {required DateTime now, StartingPrior? prior})`: each stat's score gains `-K x ln(1 - P/100) x 0.5^(ageDays/kHalfLifeDays)` where `P = kStartingStat[level]`, `ageDays` clamped >= 0. `StatsSnapshot` is unchanged except it now also reports `int? assessedLevel`.

- [ ] **Step 1: Write failing tests:** with a level-3 prior and no sets every stat is `35 +/- 0.01`; the same prior 14 days later is lower by the half-life rule and never below 0; prior plus sets adds the scores (stat above the prior-only value); a prior dated after `now` is not larger than at `now`; `completedSetsSince` omits sets from an assessment-routine session and keeps them for a normal one; provider: after an inserted settled assessment (level 3) with an assessment session of logged sets and no other history, `hasHistory` is false but stats are about 35 and `assessedLevel == 3`; a retake settling at level 2 replaces the prior (stats about 22); no assessment leaves stats exactly as before this task.
- [ ] **Step 2: Run; expect failures.** **Step 3: Implement** engine, DAO filter and provider (read `assessmentDao.latestSettled()`; invalidate points are added in Task 11). Decide whether the Stats screen's empty "No data yet" state still applies when a prior exists: it must show the stats (non-empty) when `assessedLevel != null`.
- [ ] **Step 4: Run the full suite and `flutter analyze`.** Expected: pass, baseline.
- [ ] **Step 5: Commit** (`feat: starting-level prior in stats`).

### Task 11: Assessment flow, Home card, rating screen, retake

**Files:**
- Create: `lib/providers/assessment_providers.dart`, `lib/widgets/starting_level_card.dart`, `lib/screens/assessment/assessment_rating_screen.dart`, `test/screens/assessment_flow_test.dart`
- Modify: `lib/router.dart` (route `/assessment/rate/:sessionId` with `?level=` query), `lib/screens/home/home_screen.dart` (card), `lib/screens/stats/stats_screen.dart` ("Retake starting level"), `lib/screens/workout/active_workout_screen.dart` (route to the rating screen instead of the summary when the routine's style is `assessment`), `test/screens/render_matrix_test.dart`

**Interfaces:**
- Consumes: `AssessmentDao`, `nextStep`, `levelToOffer`, `assessmentWorkout`, `statsProvider`, `RoutineDao.createRoutine` / `addExerciseToRoutine`.
- Produces: `sealed class AssessmentState` with `NotStarted`, `Offer(int level, bool easier)`, `Settled(int level)` and `final assessmentStateProvider = FutureProvider<AssessmentState>` built from `AssessmentDao.currentRun()` and `latestSettled()`. `StartingLevelCard` shows: "Find your starting level" (NotStarted), "Try level N" / "Try an easier level" (Offer), hidden (Settled). Tapping creates a routine (`name: 'Starting level - Level N'`, `style: 'assessment'`, `source: 'assessment'`, exercises from `assessmentWorkout`) and goes to `/workout/<id>`. `AssessmentRatingScreen({required int sessionId, required int level})` shows the five ratings ("Too easy" ... "Barely finished"), inserts the attempt (`settled` from `nextStep`), invalidates `assessmentStateProvider` and `statsProvider`, then shows either the next offered level or "Your level: N" with the starting stats and a button home. Retake on the Stats tab starts a new run at the previously settled level.

- [ ] **Step 1: Write failing tests:** a fresh database shows the card "Find your starting level"; tapping it creates a routine with `style == 'assessment'` containing six exercises and navigates to the workout; that routine does not appear in the Home saved-routines list; finishing the assessment workout opens the rating screen (not the summary); rating 3 at level 1 settles at 1 and the card disappears; rating 1 offers "Try level 2"; abandoning (back-button finish with sets) records no attempt and the card still offers the same level; the Stats tab "Retake" starts at the settled level; all card and rating states lay out at `kScreenMatrix` + `kShortScreenMatrix`.
- [ ] **Step 2: Run; expect failures.** **Step 3: Implement.** **Step 4: Run the full suite and `flutter analyze`.**
- [ ] **Step 5: Commit** (`feat: starting level assessment flow`).

### Task 12: Final verification and handoff

**Files:**
- Modify: Projects Vault `projects/mobile-apps/workout-app/tasks.md` and `decisions.md`

- [ ] **Step 1: Full run.** `flutter test` (all green, more than 456) and `flutter analyze` (8 infos).
- [ ] **Step 2: Upgrade check.** Run the v3 -> v4 migration test once more and state its result; confirm `git diff main..HEAD -- lib/data/tables` shows only the new `assessments_table.dart`.
- [ ] **Step 3: Build.** `flutter build apk --release --split-per-abi`; report the arm64 APK path and size.
- [ ] **Step 4: Whole-branch review** (the SDD final review) and its single fix wave.
- [ ] **Step 5: Vault.** Append dated entries to `decisions.md` (the exclusion of assessment sets from stats in favor of the prior, the kilogram storage, any exercises added) and check off the tasks in `tasks.md`; commit and push the vault. Do not push the app branch.
