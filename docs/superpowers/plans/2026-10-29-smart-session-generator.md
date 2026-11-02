# Smart Session Generator Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the one-type Type/Focus generator with a profile-driven, user-editable "formula" of role blocks (warm-up / cardio / strength / core / mobility) that fills a mixed session from the user's saved equipment, and fix the profile-reset bug.

**Architecture:** Pure-Dart domain layer (`session_formula.dart` builds a default formula from profile; `session_generator.dart` fills it from the exercise pool and prescribes sets/reps by level). The exercise library gains `role`, `tier`, `progressesTo` columns (schema v3) and grows to ~80-100 exercises, delivered by an idempotent upsert-by-name seed so upgraded installs receive it. UI: `GenerateScreen` becomes a formula editor; review/save/start flow is kept.

**Tech Stack:** Flutter, Riverpod 3, Drift (SQLite), go_router, flutter_test.

**Spec:** Projects Vault `projects/mobile-apps/workout-app/plan.md` → "Design: Smart session generator (2026-10-29)" (`/mnt/d/AI_setup/vaults/Projects_Vault/...`). Executors read it too.

## Global Constraints

- All paths are relative to `~/Projects/active/workout-app`. Work on branch `feat/smart-session-generator`.
- Toolchain on this machine: `export PATH=$HOME/fvm/default/bin:$PATH`, then plain `flutter test` / `flutter analyze` / `dart run build_runner build --delete-conflicting-outputs`. Baseline: 52 tests pass. `.g.dart` files are tracked: commit regenerated ones.
- Re-run `build_runner` after any Drift table or DAO change.
- Schema goes `2 → 3`; migration adds columns with defaults only.
- Equipment names in exercises are the lowercase of preset names in `lib/data/seed/preset_equipment.dart` (`'yoga mat'`, `'jump rope'`, `'dumbbells'`, `'kettlebell'`, `'resistance bands'`, `'pull-up bar'`, `'bench'`, `'medicine ball'`, `'barbell'`) or `'none'`; matching is via existing `isEligible`.
- Commit messages: conventional (`feat:`/`fix:`/`test:`), ASCII hyphens only, no `Co-Authored-By` line.
- No widget-test suite exists; UI tasks are verified by `flutter analyze` plus the manual walkthrough in Task 8.
- Immutability: return new lists/objects; no in-place mutation of inputs.

## Review Focus

1. Legacy/malformed `user_profile.equipment` (`'None'`, `'Dumbbells'`, `'{'`) must decode to `{}` without throwing (Task 2).
2. Profile stream still loading or errored at launch must never redirect to onboarding (Task 1).
3. Re-running the seed or upgrading from v2 must not duplicate exercises and must keep existing `id`s (routines reference them by FK) (Task 3).
4. A formula with no blocks / all counts 0 must not crash fill and must disable Generate (Tasks 5, 7).
5. Having 1 dumbbell when an exercise needs 2, or an unknown/empty level string, must still produce a full session via bodyweight fallback / beginner default (Tasks 4, 5).

---

### Task 1: Stop redirecting to onboarding while the profile loads

**Files:**
- Modify: `lib/router.dart` (redirect closure, ~lines 19-25)
- Test: `test/router_redirect_test.dart`

**Interfaces:**
- Produces: `String? onboardingRedirect({required AsyncValue<bool> hasProfile, required String location})` (top-level, in `router.dart`).

- [ ] **Step 1: Write failing tests** in `test/router_redirect_test.dart`:
  - `loading profile never redirects`: `AsyncLoading<bool>()` at `/` and at `/onboarding` → `null`.
  - `errored profile never redirects`: `AsyncError<bool>(Exception('x'), StackTrace.empty)` at `/` → `null`.
  - `no profile redirects to onboarding`: `AsyncData(false)` at `/` → `'/onboarding'`; at `/onboarding` → `null`.
  - `existing profile on onboarding goes home`: `AsyncData(true)` at `/onboarding` → `'/'`; at `/` and `/profile` → `null`.
- [ ] **Step 2: Run** `flutter test test/router_redirect_test.dart` → FAIL (symbol undefined).
- [ ] **Step 3: Implement** `onboardingRedirect` with exactly the cases above; make the `GoRouter.redirect` call it with `ref.read(hasCompletedOnboardingProvider)` (drop the `.value ?? false`). Root cause being fixed: loading was read as "no profile" and nothing redirected back out of `/onboarding`.
- [ ] **Step 4: Run** the test file → PASS; `flutter test` → all pass.
- [ ] **Step 5: Commit** `fix: do not redirect to onboarding while profile is loading` (`lib/router.dart`, `test/router_redirect_test.dart`).

---

### Task 2: Equipment stored in the profile, editable via onboarding flow

**Files:**
- Create: `lib/domain/profile_equipment.dart`, `test/domain/profile_equipment_test.dart`
- Modify: `lib/screens/onboarding/onboarding_screen.dart`, `lib/router.dart` (add `/profile` route), `lib/screens/home/home_screen.dart` (app-bar icon)
- Test: `test/data/user_profile_dao_test.dart` (add one case)

**Interfaces:**
- Produces: `String encodeEquipment(Map<String, int> equipment)`; `Map<String, int> decodeEquipment(String raw)`; `OnboardingScreen({super.key, bool editing = false})`; route `/profile` → `OnboardingScreen(editing: true)`.

- [ ] **Step 1: Write failing tests** in `profile_equipment_test.dart`: `round-trips a map` (`{'Yoga Mat':1,'Dumbbells':2}`); `'None' decodes to {}`; `legacy plain string 'Dumbbells' decodes to {}`; `malformed '{' decodes to {}`; `drops non-int and qty < 1 entries` (`'{"a":"x","b":0,"c":2}'` → `{'c':2}`); `empty string decodes to {}`. In `user_profile_dao_test.dart`: `saveProfile persists encoded equipment and it decodes back`.
- [ ] **Step 2: Run** the two test files → FAIL.
- [ ] **Step 3: Implement** the two functions with `dart:convert`, never throwing (catch `FormatException`/type errors → `{}`).
- [ ] **Step 4: Run** tests → PASS.
- [ ] **Step 5: Onboarding changes** in `onboarding_screen.dart`: add a 6th step "What equipment do you have?" using `EquipmentPicker` (`lib/widgets/equipment_picker.dart`); keep `_equipment` as a mutable `Map<String,int>` and save it via `encodeEquipment`. With `editing: true`, initial answers come from `ref.read(userProfileProvider).value` (equipment via `decodeEquipment`), and finishing does `context.pop()` instead of `go('/')`. Progress bar/step count must include the new step.
- [ ] **Step 6: Wire** the `/profile` route (outside the `ShellRoute`, like `/generate`) and add an `Icons.person_outline` `IconButton` (tooltip `'Profile'`) to `HomeScreen`'s app bar that `context.push('/profile')`.
- [ ] **Step 7: Run** `flutter analyze` (no new issues) and `flutter test` → pass.
- [ ] **Step 8: Commit** `feat: store equipment in the profile and make profile editable` (all touched files).

---

### Task 3: Schema v3 and idempotent seed (infrastructure)

**Files:**
- Modify: `lib/data/tables/exercises_table.dart`, `lib/data/database.dart`, `lib/data/seed/preset_exercises.dart`, `test/domain/workout_generator_test.dart` (fixture constructor), regenerated `*.g.dart`
- Test: `test/data/exercise_seed_test.dart`

**Interfaces:**
- Produces: `ExercisesTable` columns `role` (text, default `'strength'`), `tier` (text, default `'beginner'`), `progressesTo` (nullable text, name of the harder variant); `Future<void> seedExercises(AppDatabase db)` now upserts by `name`; helper `ExercisesTableCompanion presetExercise(String name, String muscleGroups, String equipment, String style, String instructions, {required String role, String tier = 'beginner', String? progressesTo, bool isHold = false, int requiredQty = 1})` in `lib/data/seed/exercise_seed_helper.dart`.
- Consumes: existing `ExerciseDao.getAllExercises/insertExercise/updateExercise`.

- [ ] **Step 1: Write failing tests** in `exercise_seed_test.dart` (in-memory DB):
  - `seeding twice does not duplicate exercises` (count equal after 2 runs).
  - `seeding fills only missing presets and keeps existing ids`: insert a row named `'Push-Up'` with default role/tier, run seed, assert its `id` is unchanged, its `role` is now `'strength'`, and exactly one `'Push-Up'` exists.
  - `new presets are added to a database that already has exercises` (pre-insert one old exercise, seed, assert count > 1).
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Edit the table** (three columns), bump `schemaVersion` to 3, add `if (from < 3)` in `onUpgrade` with `m.addColumn` for each new column. Run `dart run build_runner build --delete-conflicting-outputs`.
- [ ] **Step 4: Implement `seedExercises`** as: load all rows, index by name; insert presets whose name is missing; for existing presets (`isPreset == true`) update only `role`, `tier`, `progressesTo` when they differ, via `updateExercise` (never delete/reinsert). Move the existing 37 exercises to `presetExercise(...)` calls and give each an explicit `role` (yoga/stretching → `mobility`; Plank and Mountain Climber → `core`; Jumping Jack → `warmup`; other cardio/hiit → `cardio`; the rest → `strength`). Library growth happens in Task 4.
- [ ] **Step 5: Fix fixtures**: `_fakeExercise` in `workout_generator_test.dart` must pass `role: 'strength', tier: 'beginner', progressesTo: null` to the regenerated `ExercisesTableData`.
- [ ] **Step 6: Make the seed run every launch**: `seedProvider` already calls `seedExercises`; confirm no early return remains. Run `flutter test` → all pass; `flutter analyze` clean.
- [ ] **Step 7: Commit** `feat: schema v3 with exercise role/tier/progression and idempotent seed`.

---

### Task 4: Expand the exercise library

**Files:**
- Create: `lib/data/seed/exercises/{warmup,cardio,strength,core,mobility}_exercises.dart` (each exports one `List<ExercisesTableCompanion>`; move the Task 3 entries into the matching file)
- Modify: `lib/data/seed/preset_exercises.dart` (concatenate the five lists)
- Test: `test/data/exercise_library_test.dart`

**Interfaces:**
- Consumes: `presetExercise(...)` (Task 3), `isEligible` (`lib/domain/equipment_eligibility.dart`).
- Produces: a library of 80-100 exercises; role/tier values limited to `warmup|cardio|strength|core|mobility` and `beginner|intermediate|advanced`; `style` limited to the existing five (`weightlifting|cardio|hiit|yoga|stretching`).

- [ ] **Step 1: Write failing tests** against `seedExercises` on an in-memory DB:
  - `library has at least 80 exercises`.
  - `every row has a valid role, tier and style`.
  - `names are unique`.
  - `every progressesTo names an existing exercise of a higher tier` (rank beginner < intermediate < advanced).
  - `at least 8 progression chains exist, including Push-Up -> Diamond Push-Up -> Archer Push-Up`.
  - `bodyweight beginner coverage` (equipment `{}`, tier beginner): warmup ≥ 3, cardio ≥ 5, strength ≥ 5, core ≥ 4, mobility ≥ 4 eligible exercises.
  - `yoga mat + jump rope beginner coverage`: same minimums, plus ≥ 3 exercises with `equipment == 'jump rope'` and ≥ 4 with `'yoga mat'`.
  - `each preset equipment item has at least 3 exercises` (loop over the nine preset names, lowercase).
  - `1 dumbbell still yields strength coverage`: with `{'dumbbells':1}` beginner strength eligible ≥ 5 (the two-dumbbell moves drop out, bodyweight remains).
- [ ] **Step 2: Run** → FAIL (library too small).
- [ ] **Step 3: Author the exercises** to satisfy the matrix. Rules: give each new item correct `muscleGroups` tokens (comma-separated, existing vocabulary), clear 1-2 sentence `instructions`, `isHold: true` for static holds, `requiredQty: 2` for paired dumbbells. Jump rope is `cardio` (e.g. Basic Bounce → Boxer Skip → Double Under chain). Floor core/warm-up moves that benefit from a mat use `'yoga mat'` equipment while bodyweight `'none'` alternatives exist in the same role. Add at least one chain each for squat, lunge, plank, row/pull and a kettlebell or band movement.
- [ ] **Step 4: Run** `flutter test` → PASS.
- [ ] **Step 5: Commit** `feat: expand exercise library to cover all preset equipment with tiers and progressions`.

---

### Task 5: Session formula (pure domain)

**Files:**
- Create: `lib/domain/session_formula.dart`, `test/domain/session_formula_test.dart`

**Interfaces:**
- Produces:
  - `enum SessionRole { warmup, cardio, strength, core, mobility }`
  - `enum FitnessLevel { beginner, intermediate, advanced }` and `FitnessLevel levelFromProfile(String raw)` (case-insensitive; unknown/empty → `beginner`)
  - `class FormulaBlock { const FormulaBlock(this.role, this.count); final SessionRole role; final int count; FormulaBlock copyWith({SessionRole? role, int? count}); }`
  - `class SessionFormula { const SessionFormula(this.blocks); final List<FormulaBlock> blocks; int get totalCount; }`
  - `SessionFormula defaultFormula({required String goal, required String time})`

- [ ] **Step 1: Write failing tests**:
  - `time sets total`: `'15 min'`→4, `'30 min'`→7, `'45 min'`→10, `'60 min+'`→13, unknown→7.
  - `warmup block only when total >= 7` (15 min has none; 30 min starts with a `warmup` block of count 1).
  - `block order is warmup, cardio, strength, core, mobility with zero-count blocks omitted` (mobility is last).
  - `Stay active at 30 min` → cardio 2, strength 2, core 1, mobility 1 (plus warmup 1).
  - `goal tilts the mix`: Build muscle has more strength than Lose weight; Lose weight has more cardio than Build muscle (same time).
  - `unknown goal behaves like Stay active`.
  - `counts sum to the time total for every goal and time`.
  - `levelFromProfile` maps `'Intermediate'`, `'advanced'`, `''`, `'???'`.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** Main count = total − warmup. Split main count across roles by goal weights (cardio/strength/core/mobility) using largest-remainder apportionment (ties broken in that listed order):
  - Build muscle .2/.5/.2/.1 · Lose weight .45/.3/.15/.1 · Improve endurance .55/.2/.15/.1 · Stay active .3/.3/.2/.2 · Reduce stress .2/.1/.2/.5 · Improve flexibility .1/.1/.2/.6
- [ ] **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat: add session formula builder driven by goal and session time`.

---

### Task 6: Session generator (pure domain; old generator untouched)

**Files:**
- Create: `lib/domain/session_generator.dart`, `test/domain/session_generator_test.dart`

**Interfaces:**
- Consumes: `ExercisesTableData` (with `role`, `tier`), `isEligible`, `SessionRole`, `FitnessLevel`, `SessionFormula`.
- Produces:
  - `class GeneratedExercise { exercise, role (SessionRole), sets, reps?, durationSec?, restSec }`
  - `class SessionFill { final List<GeneratedExercise> exercises; final List<SessionRole> unfilled; }` (one `unfilled` entry per missing slot)
  - `class GenerateDraft { exercises, formula, level (FitnessLevel), availableEquipment (Map<String,int>); copyWith({exercises}) }`
  - `SessionFill fillFormula({required List<ExercisesTableData> pool, required SessionFormula formula, required Map<String,int> availableEquipment, required FitnessLevel level, Random? random})`
  - `GeneratedExercise? pickReplacement({required List<ExercisesTableData> pool, required Set<int> excludeExerciseIds, required Map<String,int> availableEquipment, required SessionRole role, required FitnessLevel level, Random? random})`
  - `GeneratedExercise prescribe(ExercisesTableData e, SessionRole role, FitnessLevel level)`

- [ ] **Step 1: Write failing tests** using a small fixture pool (build `ExercisesTableData` with all fields incl. `role`/`tier`):
  - `fillFormula only uses exercises whose role matches the block`.
  - `no exercise appears twice`.
  - `a beginner never receives an advanced-tier exercise; an advanced user may receive beginner ones`.
  - `equipment-specific exercises are preferred`: pool has a `'jump rope'` cardio and a `'none'` cardio, formula cardio×1, equipment `{'jump rope':1}` → the rope one (run 20 times).
  - `exercises needing unavailable equipment are excluded` (no rope → no rope exercise).
  - `1 dumbbell: a requiredQty 2 exercise is excluded and a bodyweight one fills the slot`.
  - `prefers an unused muscle group within a block`: two chest + one back strength, strength×2 → result contains the back exercise (20 runs).
  - `unfilled reports each missing slot`: strength×3 with one strength exercise → 1 exercise, `unfilled == [strength, strength]`.
  - `empty formula and empty pool return an empty fill without throwing`.
  - `pickReplacement returns same-role, non-excluded exercise, else null`.
  - `prescribe` table (below): strength intermediate non-hold → 3 sets, 10 reps, rest 60; core advanced hold → reps null, 60 s, 3 sets; cardio beginner → 2 sets, 30 s, rest 30; mobility advanced → 1 set, 60 s, rest 15; warmup beginner → 1 set, 30 s, rest 10.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement `prescribe`** (values are beginner/intermediate/advanced):
  - strength: sets 2/3/4, reps 8/10/12, rest 60/60/45
  - core: sets 2/3/3, reps 12/15/20, rest 45/30/30
  - cardio: sets 2/3/4, duration 30/40/45 s, rest 30/20/15
  - warmup: 1 set, duration 30/40/45 s, rest 10
  - mobility: 1 set, duration 30/45/60 s, rest 15
  - any `isHold` exercise: reps null, duration 30/45/60 s, sets and rest from its role's row.
- [ ] **Step 4: Implement `fillFormula`/`pickReplacement`.** Per block, per slot: candidates = pool rows with matching role, tier rank ≤ level rank, `isEligible`, and id not already chosen (including earlier blocks). Pick the max of `2 * (first muscle token not yet used in this block) + (equipment != 'none' ? 1 : 0) + random.nextDouble() * 0.5`. No candidates → append the role to `unfilled`. Never mutate inputs.
- [ ] **Step 5: Run** → PASS.
- [ ] **Step 6: Add acceptance test** to `test/data/exercise_library_test.dart` using the real seed: for `defaultFormula('Stay active','30 min')`, beginner, equipment `{'Yoga Mat':1,'Jump Rope':1}`, 20 runs with different `Random(seed)` → `unfilled` empty, 7 exercises, ≥ 1 exercise with equipment `'jump rope'` and ≥ 1 with `'yoga mat'`. Also loop all levels × all four times with `{}` equipment → `unfilled` empty.
- [ ] **Step 7: Run** `flutter test` → PASS.
- [ ] **Step 8: Commit** `feat: add formula-driven session generator with level-based prescription`.

---

### Task 7: Formula editor UI and switch-over

**Files:**
- Modify: `lib/screens/generate/generate_screen.dart` (rewrite), `lib/screens/generate/review_workout_screen.dart`, `lib/router.dart` (import swap)
- Delete: `lib/domain/workout_generator.dart`, `lib/domain/exercise_classifier.dart`, `test/domain/workout_generator_test.dart`, `test/domain/exercise_classifier_test.dart`

**Interfaces:**
- Consumes: `defaultFormula`, `levelFromProfile`, `decodeEquipment`, `fillFormula`, `pickReplacement`, `GenerateDraft` (Tasks 2, 5, 6), `userProfileProvider`.

- [ ] **Step 1: Rewrite `GenerateScreen`.** Watch `userProfileProvider`; once loaded, build an inner stateful editor initialised from `defaultFormula(goal: p.goal, time: p.timePref)`, level from `levelFromProfile(p.level)`, equipment from `decodeEquipment(p.equipment)`. Editor shows: a header with the level and a "Reset to suggested" button; a `ReorderableListView` of block rows (role label, − / count / + stepper clamped 0-6, remove button); an "Add block" action choosing a role; an `ExpansionTile` "Equipment" with `EquipmentPicker` (changes apply to this session only; profile edits persist via `/profile`); a `FilledButton` Generate that is disabled while `formula.totalCount == 0`.
- [ ] **Step 2: Generate action**: load the pool, call `fillFormula`; empty result → existing "No exercises match..." snackbar and stay; non-empty with `unfilled` → push review and show a snackbar naming how many slots could not be filled; push `/generate/review` with the new `GenerateDraft`.
- [ ] **Step 3: Update `ReviewWorkoutScreen`**: `_swap` calls `pickReplacement` with the tapped exercise's `role` and `draft.level`; `_regenerate` calls `fillFormula(draft.formula, ...)` and uses `.exercises`; default save name `'Mixed · <date>'`; `createRoutine` gets `style: 'mixed'`, `level: draft.level.name`; show the exercise's role as the tile subtitle if the tile has a spare line. Keep remove/swap/save/start behaviour unchanged.
- [ ] **Step 4: Delete** the four old files, fix imports (`router.dart` imports `GenerateDraft` from `session_generator.dart`), then `grep -rn "WorkoutType\|focusTag\|typeOfStyle\|focusTagsOf" lib test` must return nothing.
- [ ] **Step 5: Run** `flutter analyze` (clean) and `flutter test` (all pass).
- [ ] **Step 6: Commit** `feat: replace type/focus generator with editable formula editor`.

---

### Task 8: Docs, vault, and on-device walkthrough

**Files:**
- Modify: `README.md` (generator section), `CLAUDE.md` (Structure: `domain/` now holds formula + generator; seed is idempotent upsert), Projects Vault `projects/mobile-apps/workout-app/{tasks.md,decisions.md,plan.md}`

- [ ] **Step 1: Update README.md and CLAUDE.md** to describe the formula flow, the profile equipment, and the seed upsert rule ("add new presets by appending to the seed lists; never rely on a fresh database").
- [ ] **Step 2: Vault**: pull, append a dated `decisions.md` entry (formula model, upsert seed, dropped `altEquipment` in favour of bodyweight fallback), tick/add items in `tasks.md`, set `plan.md` status to shipped; commit and push the vault.
- [ ] **Step 3: Manual walkthrough on a real device as an UPGRADE install over the existing app** (wireless ADB; fresh install skips the migration): launch (profile does not re-ask; kill and relaunch twice), Home → Profile → set Yoga Mat + Jump Rope → Generate shows a suggested formula → edit counts, reorder, add/remove a block → Generate yields ≥ 5 mixed exercises incl. rope and mat moves → swap one, remove one → Save → Start → `ActiveWorkoutScreen` runs it. Record results in the vault `tasks.md`.
- [ ] **Step 4: Commit** docs `docs: document formula generator and seed upsert`.
