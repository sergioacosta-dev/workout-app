# Warrior Monk Plan Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A 30-day Shaolin-style plan whose training days are one written ritual that gets harder week by week.

**Architecture:** `PlanStep` gains a third kind, a ritual: a fixed list of `PlanMove`s. Starting a ritual day turns those into the existing `GenerateDraft` (marked `fixed`) and opens the existing Review screen. No database change.

**Tech Stack:** Flutter (`~/fvm/versions/stable/bin/flutter`), Riverpod, Drift, flutter_test.

**Spec:** Projects_Vault `projects/mobile-apps/workout-app/plan.md`, section "Warrior Monk plan (design, 2026-12-11)".

## Global Constraints

- Work in `~/worktrees/warrior-monk/03-projects/active/workout-app`, branch `feat/warrior-monk` (from `feat/workout-plans`).
- Plan key `warrior_monk`, name `Warrior Monk`, blurb `The same ritual daily: breathe, stand, strike, condition, be still.`
- 30 days; days 7, 14, 21, 28 are rest. No equipment (`none`) for every move.
- Same numbers for every profile level.
- No new packages, no schema change.

**One change from the spec (needs approval):** Bow, Crane and both kicks get 2 sets every week (one per side), not 3-4. With 4 sets, week 4 runs about 55 minutes; with 2 it is the approved 45.

## Review Focus

- Profile level Advanced: the ritual is identical to Beginner (Task 2 test).
- Two-sided move: the instructions say which side each set is (Task 1 test).
- Every move removed on Review: a message that does not mention Regenerate, and Save is disabled (Task 3 test).
- Home location with no equipment at all: a ritual day still starts, with no place chips (Task 3 test).
- Long labels at 360 px and text scale 1.3 do not overflow (Task 3, render matrix).

---

### Task 1: The eight new moves

**Files:**
- Modify: `lib/data/seed/exercises/{strength,cardio,mobility}_exercises.dart`, `lib/data/coaching/coaching_library.dart`
- Create: `lib/data/coaching/shaolin_coaching.dart` (`const Map<String, Coaching> shaolinCoaching`)
- Test: `test/data/gap_exercises_test.dart`, `test/data/coaching_test.dart`

**Produces:** presets named exactly as below, all `none`, tier `beginner`.

| Name | role | muscles | style | isHold |
|---|---|---|---|---|
| Horse Stance | strength | quads,glutes | weightlifting | yes |
| Bow Stance | strength | quads,glutes | weightlifting | yes |
| Crane Stance | strength | glutes,calves,core | weightlifting | yes |
| Horse Stance Punch | cardio | shoulders,quads,core | cardio | no |
| Front Kick | cardio | quads,core | cardio | no |
| Side Kick | cardio | glutes,core | cardio | no |
| Seated Breathing | mobility | core | yoga | yes |
| Seated Stillness | mobility | core | yoga | yes |

Bow, Crane, Front Kick and Side Kick instructions contain the sentence `Left side on odd sets, right side on even sets.` and their coaching has `oneSided: true`.

- [ ] **Step 1:** In `gap_exercises_test.dart` change the count 240 to 248 and add:

```dart
test('two-sided ritual moves say which side each set is', () {
  for (final n in ['Bow Stance', 'Crane Stance', 'Front Kick', 'Side Kick']) {
    expect(byName[n]!.instructions, contains('Left side on odd sets'), reason: n);
  }
});
```

Add `shaolinCoaching` to the `parts` list in `coaching_test.dart`.
- [ ] **Step 2:** Run `flutter test test/data`. Expected: FAIL (240 rows, `shaolinCoaching` undefined).
- [ ] **Step 3:** Add the presets and coaching (limits are in `coaching_test.dart`). Kicks: keep them low, controlled, never locking the knee. Horse Stance: thighs only as low as the knees allow.
- [ ] **Step 4:** Run `flutter test`. Expected: PASS. A seeded generator test that shifts because the pools grew is updated only if its assertion is about which exercise is picked.
- [ ] **Step 5:** Commit `feat: add stances, strikes and breathing moves`.

### Task 2: Ritual days and the Warrior Monk plan

**Files:**
- Create: `lib/domain/warrior_monk.dart`
- Modify: `lib/domain/plans.dart`
- Test: `test/domain/plans_test.dart`

**Produces:**
- `class PlanMove { const PlanMove(String name, SessionRole role, {required int sets, int? reps, int? seconds, required int restSec}); }` (in `plans.dart`)
- `const PlanStep.ritual(List<PlanMove> moves, String time)`; `List<PlanMove>? get moves`; `isRest` is `type == null && moves == null`
- `String get label` on `PlanStep`: `Rest`, `Ritual · 30 min`, or `Full body · 15 min`
- `List<PlanStep> warriorMonkSteps()` (in `warrior_monk.dart`)

Order and values. Columns are days 1-6, 8-13, 15-20, 22-27, 29-30.

| Move (role) | sets | value | rest s |
|---|---|---|---|
| Seated Breathing (mobility) | 1 | 120 s | 0 |
| Shoulder Rolls, Arm Circles, Hip Circles, Leg Swings, Ankle Circles (warmup) | 1 | 30 s | 5 |
| Horse Stance (strength) | 3,3,4,4,4 | 30,45,60,75,90 s | 15 |
| Bow Stance, Crane Stance (strength) | 2 | 30,45,60,75,90 s | 15 |
| Horse Stance Punch (cardio) | 3,3,4,4,4 | 30,40,40,45,45 s | 15 |
| Front Kick, Side Kick (cardio) | 2 | 30,40,40,45,45 s | 15 |
| Push-Up (strength) | 3,3,4,4,4 | 8,10,10,12,15 reps | 30 |
| Bodyweight Squat (strength) | 3,3,4,4,4 | 12,15,15,20,25 reps | 30 |
| Plank (core) | 3,3,4,4,4 | 30,40,45,60,60 s | 30 |
| Seated Stillness (mobility) | 1 | 180,240,300,360,480 s | 0 |

`time` per column: `30 min`, `35 min`, `40 min`, `45 min`, `50 min`.

- [ ] **Step 1:** In `plans_test.dart`: add `'warrior_monk': 30` and rename the test to `seven plans ...`; limit the two type-based loops to `s.type != null`; add:

```dart
test('warrior monk: rest weekly, same order, harder each week', () {
  final s = planByKey('warrior_monk')!.steps;
  expect([for (var i = 0; i < 30; i++) if (s[i].isRest) i + 1], [7, 14, 21, 28]);
  final names = s[0].moves!.map((m) => m.name).toList();
  expect(names, hasLength(16));
  for (final d in s.where((d) => !d.isRest)) {
    expect(d.moves!.map((m) => m.name), names);
  }
  PlanMove horse(int i) => s[i].moves!.firstWhere((m) => m.name == 'Horse Stance');
  expect([for (final i in [0, 7, 14, 21, 28]) (horse(i).sets, horse(i).seconds)],
      [(3, 30), (3, 45), (4, 60), (4, 75), (4, 90)]);
  expect(s[0].label, 'Ritual · 30 min');
});

test('every ritual move is a preset that needs no equipment', () async {
  // seed an in-memory database as the fill test does
  for (final m in planByKey('warrior_monk')!.steps.expand((s) => s.moves ?? const <PlanMove>[])) {
    final e = pool.firstWhere((e) => e.name == m.name);
    expect(e.equipment, 'none', reason: m.name);
    expect(e.role, m.role.name, reason: m.name);
    expect((m.reps == null) != (m.seconds == null), isTrue, reason: m.name);
  }
});
```

- [ ] **Step 2:** Run `flutter test test/domain/plans_test.dart`. Expected: FAIL (`moves` undefined).
- [ ] **Step 3:** Implement; `warriorMonkSteps()` indexes the columns with `min(day ~/ 7, 4)`. Append the plan last in `kPlans`.
- [ ] **Step 4:** Run the same test. Expected: PASS.
- [ ] **Step 5:** Commit `feat: define the Warrior Monk plan`.

### Task 3: Start a ritual day

**Files:**
- Modify: `lib/domain/session_generator.dart` (`GenerateDraft`), `lib/screens/plans/{start_plan_day,plan_home_card,plan_detail_screen}.dart`, `lib/screens/generate/review_workout_screen.dart`
- Test: `test/screens/plans_screen_test.dart`, `test/screens/render_matrix_test.dart`

**Consumes:** `PlanStep.moves`, `PlanStep.label`.
**Produces:** `GenerateDraft.fixed` (`bool`, default false, kept by `copyWith`).

- [ ] **Step 1:** Add widget tests using the file's existing helpers, with `startRun('warrior_monk')`:

```dart
// 'a ritual day opens as written, with no swap or regenerate'
expect(find.byType(PlanPlacePicker), findsNothing); // on the Home card
// tap Start
expect(find.text('Seated Breathing'), findsOneWidget);
expect(find.byTooltip('Swap exercise'), findsNothing);
expect(find.text('Regenerate'), findsNothing);
// tap Save & Start: the routine has 16 exercises in ritual order and planStep 0

// 'removing every move says so without mentioning regenerate'
expect(find.textContaining('regenerate'), findsNothing);
// both bottom buttons disabled
```

Add the ritual detail screen to the render matrix beside `PlanDetailScreen(planKey: 'challenge30')`, and the Review screen with an Advanced profile's ritual draft.
- [ ] **Step 2:** Run `flutter test test/screens/plans_screen_test.dart`. Expected: FAIL (null check on `step.time`).
- [ ] **Step 3:** In `_open`, when `step.moves != null`, build `GeneratedExercise`s by name from the pool (`durationSec: m.seconds`), with `formula: const SessionFormula([])` and `fixed: true`; a missing name throws, which the button already reports. Use `step.label` in both screens. Show `PlanPlacePicker` only when `step.type != null`. On Review, hide Regenerate and Swap when `fixed`; its empty text is `No exercises left. Go back and start the day again.`
- [ ] **Step 4:** Run `flutter test` and `flutter analyze`. Expected: all pass, no errors or warnings.
- [ ] **Step 5:** Commit `feat: start Warrior Monk ritual days`.
- [ ] **Step 6:** `flutter build apk --release --split-per-abi`; copy the arm64 APK to `/mnt/d/AI_setup/builds/warrior-monk-v1.apk`.
