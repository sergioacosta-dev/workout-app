# Gym Equipment Catalog Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Cover a full gym and common home gear, with exercises that require everything they really need.

**Architecture:** An exercise's `equipment` text holds one or more names joined by `+`; the first is the loaded one. The equipment list becomes a Dart constant (groups, Full gym set), so typed custom items disappear. No schema change.

**Tech Stack:** Flutter, Riverpod, Drift. No new packages.

**Spec:** `/mnt/d/AI_setup/vaults/Projects_Vault/projects/mobile-apps/workout-app/plan.md`, section "Gym equipment catalog (2026-11-28)".

## Global Constraints

- New branch `feat/gym-equipment` from `feat/workout-places`. Flutter is `~/fvm/versions/stable/bin/flutter`.
- No new packages. No database schema change (the `equipment` table stays, unused).
- Installs over the current app. The name cleanup is safe on every launch.
- Every preset has coaching, so an exercise is added only together with its coaching. Coaching format and limits: `lib/domain/coaching.dart`, `test/data/coaching_test.dart`; rep-counted moves need `rep:`.
- Every preset feeds at least one stat (known muscle tags); every new strength preset has a push, pull or legs primary muscle.
- Copy: "Full gym", "Needs: barbell, bench, squat rack", "Start with the lightest setting."
- Widget tests: `--timeout 60s`; `pump(Duration.zero)` before `db.close` when a Drift stream is watched; one write per `runAsync`.
- Run `/verify` before each commit.

## Review Focus

- A place saved before the update with typed names (`" squat rack "`, `"TREADMILL"`, `"Sandbag"`): matches become the built-in item, others go, dumbbell weights and unit untouched (Task 2).
- Full gym on a place that already has dumbbell weights or counts: nothing lowered or removed (Task 2).
- A place with only part of a multi-item requirement (barbell, no rack) never gets that exercise, in generate, swap or Library (Task 1).
- An old saved workout with a retagged exercise (Barbell Squat, place without rack) still opens and logs (Task 1).
- Formula with several cardio blocks, or no cardio block: one machine at most, right minutes, no unfilled slots reported for the replaced ones (Task 3).

---

### Task 1: Multi-item requirements

**Files:**
- Create: `lib/domain/equipment_needs.dart`, `test/domain/equipment_needs_test.dart`
- Modify: `lib/domain/equipment_eligibility.dart`, `lib/domain/practice_plan.dart` (`weightAdvice`), `lib/screens/workout/active_workout_screen.dart` (`_usesDumbbells`, `_takesWeight`), `lib/screens/library/exercise_detail_screen.dart`, and their tests

**Interfaces (produces):**
- `List<String> equipmentNeeds(String raw)`: lower-cased names split on `+`; `none` or empty gives `[]`.
- `String primaryEquipment(String raw)`: first need, else `'none'`.
- `String equipmentLabel(String raw)`: `'No equipment'` or `'Needs: a, b, c'`.
- `bool takesWeight({required String equipment, required bool isHold})`
- `isEligible` keeps its signature: every need must be available; `requiredQty` applies to the first, the rest need 1.

`takesWeight`, decided by equipment, not role (Medicine Ball Slam is cardio and keeps its box): false for no needs; true for primary `dumbbells`; false when `isHold`; false for primary in `{jump rope, treadmill, exercise bike, elliptical, rowing machine, stair climber, battle ropes, assisted pull-up machine, foam roller, suspension straps, ab wheel, stability ball}`; else true (so pull-up bar and dip moves keep their box).

`weightAdvice` switches on the primary. Add: `ez curl bar`, `trap bar` use the barbell text; `cable machine, smith machine, leg press, hack squat machine, leg extension machine, leg curl machine, hip abductor machine, hip adductor machine, calf raise machine, lat pulldown machine, seated row machine, chest press machine, shoulder press machine, pec deck` give "Start with the lightest setting."; `assisted pull-up machine` gives "Start with plenty of assistance." (lightest would be hardest).

- [ ] **Step 1: Write failing tests.**

```dart
expect(equipmentNeeds('Barbell+bench+squat rack'), ['barbell', 'bench', 'squat rack']);
expect(equipmentNeeds('none'), isEmpty);
expect(equipmentLabel('dumbbells+bench'), 'Needs: dumbbells, bench');
// eligibility: 'barbell+bench' is false with only {'Barbell': 1}; true with both
// 'dumbbells+bench', requiredQty 2: {'Dumbbells': 2, 'Bench': 1} true; {'Dumbbells': 1, 'Bench': 2} false
expect(takesWeight(equipment: 'pull-up bar', isHold: false), isTrue);
expect(takesWeight(equipment: 'medicine ball', isHold: false), isTrue); // Medicine Ball Slam
expect(takesWeight(equipment: 'jump rope', isHold: false), isFalse);
expect(takesWeight(equipment: 'treadmill', isHold: false), isFalse);
expect(takesWeight(equipment: 'assisted pull-up machine', isHold: false), isFalse);
expect(takesWeight(equipment: 'dumbbells+bench', isHold: true), isTrue);
```
Also: `weightAdvice` for `'dumbbells+incline bench'` names the dumbbell; a machine and the assisted text; the workout screen opens a saved routine whose exercise needs gear the place lacks and logs a set; exercise page shows `equipmentLabel`.

- [ ] **Step 2:** Run the new and changed test files. Expected: FAIL (functions undefined).
- [ ] **Step 3:** Implement; replace every direct `equipment ==` comparison (`grep -rn "\.equipment\b" lib`). Delete `ExerciseDao.getByEquipment` and its test (only the test calls it, and exact matching breaks with joined names).
- [ ] **Step 4:** `flutter test`. Expected: all pass.
- [ ] **Step 5: Commit** `feat: exercises can require several items`.

### Task 2: Catalog, grouped picker, Full gym, no custom names

**Files:**
- Create: `lib/domain/equipment_catalog.dart`, `test/domain/equipment_catalog_test.dart`
- Modify: `lib/widgets/equipment_picker.dart`, `lib/data/daos/place_dao.dart`, `lib/providers/database_provider.dart`, `lib/data/database.dart`
- Delete: `lib/data/seed/preset_equipment.dart`, `lib/data/daos/equipment_dao.dart`, `lib/providers/equipment_providers.dart`, `test/data/equipment_seed_test.dart`, `test/data/equipment_dao_test.dart`

**Interfaces (produces):**
- `const List<(String, List<String>)> kEquipmentGroups`, display names:
  - Free weights: Dumbbells, Barbell, EZ Curl Bar, Trap Bar, Kettlebell, Medicine Ball
  - Racks and benches: Squat Rack, Bench, Incline Bench, Preacher Bench, Back Extension Bench, Pull-up Bar, Dip Station
  - Cables and machines: Cable Machine, Smith Machine, Leg Press, Hack Squat Machine, Leg Extension Machine, Leg Curl Machine, Hip Abductor Machine, Hip Adductor Machine, Calf Raise Machine, Lat Pulldown Machine, Seated Row Machine, Chest Press Machine, Shoulder Press Machine, Pec Deck, Assisted Pull-up Machine
  - Cardio: Treadmill, Exercise Bike, Elliptical, Rowing Machine, Stair Climber, Jump Rope
  - Other gear: Suspension Straps, Plyo Box, Battle Ropes, Ab Wheel, Foam Roller, Stability Ball, Resistance Bands, Yoga Mat, Chair, Sturdy Table, Doorframe
- `const kNotInFullGym = {'Chair', 'Sturdy Table', 'Doorframe'}`
- `OwnedEquipment withFullGym(OwnedEquipment owned)`: adds each other item at count 1 if absent; without dumbbell weights sets Dumbbells to at least 2; never lowers or removes; weights and unit unchanged.
- `OwnedEquipment cleanedEquipment(OwnedEquipment owned)`: each `counts` key matched trimmed and case-insensitively to the catalog is renamed (collision keeps the larger count); others dropped.
- `Future<void> PlaceDao.cleanEquipmentNames()`: applies it to every place, writing only changed rows. Called from `seedProvider`.

Saved-workout cards: `routine_card.dart` shows `routines.equipment`, which review currently fills with every ticked item (42 with Full gym). Add `String equipmentSummary(Iterable<String> needsTexts)` to the catalog file: the distinct needs of the given exercises, in catalog order and display spelling, joined with ", "; none gives "No equipment". `review_workout_screen._save` passes the saved exercises' equipment texts. Also modify `lib/screens/generate/review_workout_screen.dart`. Already saved cards are not rewritten.

Picker: group headings from `kEquipmentGroups`; a "Full gym" button above them (it therefore appears in the place editor, onboarding and New workout); no "Add equipment"; no quantity steppers (only dumbbells ever need more than one, and they have their own weight list). Rows build from the constant, so there is no loading state.

- [ ] **Step 1: Write failing tests.**

```dart
final owned = cleanedEquipment(OwnedEquipment(
  counts: {' squat rack ': 1, 'TREADMILL': 1, 'Sandbag': 2, 'Yoga Mat': 1},
  dumbbellsKg: {10.0: 2}, unit: WeightUnit.kg));
expect(owned.counts, {'Squat Rack': 1, 'Treadmill': 1, 'Yoga Mat': 1});
expect(owned.dumbbellsKg, {10.0: 2});
expect(owned.unit, WeightUnit.kg);
expect(cleanedEquipment(owned).encode(), owned.encode()); // idempotent

final full = withFullGym(const OwnedEquipment(counts: {'Chair': 1, 'Barbell': 3}));
expect(full.counts['Dumbbells'], 2);
expect(full.counts['Barbell'], 3);
expect(full.counts['Chair'], 1);
expect(full.counts.containsKey('Doorframe'), isFalse);
// with weights {4.54: 1}: weights unchanged, no 'Dumbbells' entry in counts
// catalog: 45 unique names; withFullGym(empty) has 42
```
`equipmentSummary(['dumbbells+bench', 'none', 'bench'])` is `'Dumbbells, Bench'`; `equipmentSummary(['none'])` is `'No equipment'`; saving from review on a Full gym place stores only the chosen exercises' gear.
Widget: Full gym ticks Treadmill and leaves Chair unticked and reports it through `onChanged`; group headings show; "Add equipment" and quantity steppers are gone. DAO: `cleanEquipmentNames` fixes two places.

- [ ] **Step 2:** Run those files. Expected: FAIL.
- [ ] **Step 3:** Implement. Remove `EquipmentDao` from `database.dart` (keep the table), run build_runner, update tests that used the old picker or DAO.
- [ ] **Step 4:** `flutter test`. Expected: all pass.
- [ ] **Step 5: Commit** `feat: built-in gym catalog with Full gym`.

### Task 3: Cardio machine rules

**Files:**
- Modify: `lib/domain/session_generator.dart`, `lib/screens/generate/review_workout_screen.dart`, `lib/domain/rep_range.dart`, `lib/screens/workout/active_workout_screen.dart`, `lib/domain/stat_engine.dart`, and their tests

**Interfaces:**
- Consumes: `primaryEquipment`.
- Produces: `const kCardioMachines = {'treadmill','exercise bike','elliptical','rowing machine','stair climber'}` (in `equipment_needs.dart`); `bool isCardioMachine(ExercisesTableData e)` (role cardio and primary in the set); `const kMachineSecondsPerSlot = 240`; `String formatDuration(int seconds)`: whole minutes from 120 s up (`'12 min'`), else `'${seconds}s'`; `pickReplacement(..., int? machineSeconds)`.

Rules: only the first cardio slot of the whole formula may pick a machine. If it does, it gets 1 set of `kMachineSecondsPerSlot x (total count of all cardio blocks)`, rest 15, and every other cardio slot is skipped without being reported unfilled. Otherwise later cardio slots exclude machines. `pickReplacement` excludes machines unless `machineSeconds` is given (the review screen passes the replaced row's duration when it is a machine); a replacement machine keeps that duration, a non-machine gets the normal prescription.

Display with `formatDuration` in `prescriptionText`, the "Go for" line and the last-time card. Stats: for a cardio machine, `setValue` counts `holdSec / 12` (240 s = the 20 of one beginner 2 x 30 s slot).

- [ ] **Step 1: Write failing tests** with synthetic pools:

```dart
// pool: one machine only for cardio, formula [cardio 2, strength 1, cardio 1]
expect(cardio.single.sets, 1);
expect(cardio.single.durationSec, 720);
expect(fill.unfilled.where((r) => r == SessionRole.cardio), isEmpty);
// pool: machine + 3 bodyweight cardio, 50 seeds: never more than one machine;
// when a machine appears it is the only cardio exercise
// no cardio block: no machine
// pickReplacement: no machineSeconds -> never a machine; 720 -> a machine keeps 720
expect(formatDuration(240), '4 min');
expect(formatDuration(60), '60s');
expect(formatDuration(150), '150s');
expect(setValue(machineSet(holdSec: 240)), 20);
```
Also: review screen time estimate for a 720 s machine row is 12 min; workout screen shows "Go for 12 min".

- [ ] **Step 2:** Run them. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** `flutter test`. Expected: all pass.
- [ ] **Step 5: Commit** `feat: one steady cardio machine per session`.

### Task 4: Ten sample exercises, retags, review APK, STOP

**Files:**
- Modify: `lib/data/seed/exercises/*.dart`; Create: `lib/data/coaching/gym_strength_coaching.dart`, `lib/data/coaching/gym_other_coaching.dart`; register in `coaching_library.dart` and in the parts list of `coaching_test.dart`
- Test: `test/data/gym_exercises_test.dart` (new), `test/data/gap_exercises_test.dart` (total count), `test/data/exercise_library_test.dart`

| Name | equipment | qty | role |
|---|---|---|---|
| Barbell Bench Press | barbell+bench+squat rack | 1 | strength |
| Incline Dumbbell Press | dumbbells+incline bench | 2 | strength |
| Cable Triceps Pushdown | cable machine | 1 | strength |
| Lat Pulldown | lat pulldown machine | 1 | strength |
| Leg Press | leg press | 1 | strength |
| Treadmill Walk or Jog | treadmill | 1 | cardio |
| Suspension Row | suspension straps | 1 | strength |
| Kneeling Ab Wheel Rollout | ab wheel | 1 | core |
| Foam Roll Quads | foam roller | 1 | mobility (hold) |
| Trap Bar Deadlift | trap bar | 1 | strength |

All beginner tier. Retags: Barbell Squat `barbell+squat rack`; Barbell Overhead Press `barbell+squat rack` (its coaching starts from a rack); Dumbbell Bench Press `dumbbells+bench`. Audit every other preset's instructions and coaching setup for gear its tag omits; gear offered as an option ("bench, chair or your thigh") is not required. Record each extra retag in the ledger.

- [ ] **Step 1: Write failing tests:** the ten rows above (equipment, qty, role, tier, with coaching); the three retags; every preset's `equipmentNeeds` are all in the catalog (compare lower-cased); every preset has non-empty `statWeights`. Update `_presetEquipment` counting in the library test to count exercises whose needs contain the item, and the preset total in the gap test (172).
- [ ] **Step 2:** Run `test/data`. Expected: FAIL.
- [ ] **Step 3:** Add the exercises and coaching.
- [ ] **Step 4:** `flutter test` and `flutter analyze`. Expected: all pass; no new analyzer issues (8 existing). Add layout cases to the render matrix (full-catalog picker; a three-item "Needs" line; a Home card for a workout saved from a Full gym place) and view the PNGs at 360x640 1.3.
- [ ] **Step 5: Commit** `feat: sample gym exercises and requirement retags`.
- [ ] **Step 6:** Build `flutter build apk --release --split-per-abi`, serve it, and **STOP for Sergi's review** of the ten guides and the picker. Say plainly that most new items have no exercises yet.

### Task 5: The rest of the catalog (only after Sergi approves the samples)

**Files:** `lib/data/seed/exercises/*.dart`, the gym coaching files (split further to stay under 800 lines), tests as in Task 4.

Add exercises in the approved style until the coverage tests pass, about 60-80 more. Apply Sergi's review notes to all of them. Machine basics are beginner; technical free-weight moves (cleans, front squats, good mornings and the like) are intermediate or advanced. Main items (Barbell, Cable Machine, Bench) get at least 5 exercises; each other new machine at least 1; each cardio machine at least 1.

- [ ] **Step 1: Write the failing coverage test:** for every catalog item, at least one beginner exercise needs it and is eligible with `withFullGym` plus Chair, Sturdy Table and Doorframe; the minimums above.
- [ ] **Step 2:** Run it. Expected: FAIL, listing uncovered items.
- [ ] **Step 3:** Add exercises group by group (free weights and racks; cables; machines; cardio; other), running `test/data` after each group, one commit per group.
- [ ] **Step 4:** Add a generator test: Full gym beginner, every goal and duration, 20 seeds: no unfilled slots, at most one machine, every picked exercise eligible. Run `flutter test`. Expected: all pass.
- [ ] **Step 5: Commit** `feat: complete gym exercise catalog`.

### Task 6: Final checks and APK

- [ ] **Step 1:** `flutter test`, `flutter analyze`. Expected: all pass, 8 existing issues.
- [ ] **Step 2:** One fresh reviewer for the whole branch (if native execution), reading the name cleanup, eligibility and coaching safety first.
- [ ] **Step 3:** Fix Critical and Important findings, rebuild the APK, serve it, update the vault (`plan.md`, `tasks.md`, `decisions.md`). Sergi's phone check: each place kept its items; Full gym works; a Gym workout shows sensible machines and cardio minutes; old saved workouts still open.
