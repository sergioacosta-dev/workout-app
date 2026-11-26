# Exercise Library and Practice Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A Library tab to browse exercises, read form coaching, and run a practice session that saves nothing.

**Architecture:** Coaching text is const Dart data keyed by preset name, joined to DB exercises at display time. All practice logic (mode, timed script, weight advice, filtering) is pure Dart in `lib/domain/`. Beep and keep-screen-on go through a small `PracticeCues` interface backed by an Android method channel.

**Tech Stack:** Flutter (`~/fvm/default/bin/flutter`), Riverpod 3, Drift, go_router, Kotlin (MainActivity only).

**Spec:** vault `projects/mobile-apps/workout-app/plan.md`, section "Design: Exercise library and practice" (`/mnt/d/AI_setup/vaults/Projects_Vault/`).

## Global Constraints

- Branch `feat/exercise-library`. Schema stays v4. No new packages. No codegen needed.
- Practice writes nothing to the database.
- AppPalette / theme colors only (`test/theme/` stray-color guard). Files under 400 lines where practical, 800 max.
- Practice screen copy, always visible: `Move slowly. Stop if anything hurts.`
- Exercise page copy: `Written guidance can't see your form. If something hurts, stop and ask a qualified person.`
- No medical or injury-prevention claims in coaching text. Plain words, one instruction per line.
- Paced mode: 5 reps, lower 3 s, hold 1 s, lift 1 s. Get-ready 5 s. Timer 30 s default, 10-120 s in steps of 5.
- TDD. Commit per task. **No Co-Authored-By or session trailers.**
- Do not merge or push without Sergi's say-so.

## Review Focus

1. App backgrounded or screen locked mid-practice: the clock pauses, nothing beeps, it stays paused on return. (Task 6)
2. Leaving mid-practice with Back: timer cancelled, `keepAwake(false)` sent, no later beeps. (Task 6)
3. Platform cues unavailable or throwing: practice continues on screen. (Task 5)
4. Search + filters match nothing: "Clear filters" must also turn off "Only what I can do", or the list can stay empty. (Task 3)
5. Double-tap on Start or Resume: the clock must not run double speed. (Task 6)

---

### Task 1: Coaching model and 10 sample entries

**Files:**
- Create: `lib/domain/coaching.dart`
- Create: `lib/data/coaching/coaching_library.dart`, plus `strength_dumbbell_coaching.dart`, `strength_bodyweight_coaching.dart`, `strength_equipment_coaching.dart`, `core_coaching.dart`, `mobility_coaching.dart`, `cardio_coaching.dart`, `warmup_coaching.dart` in the same folder
- Test: `test/data/coaching_test.dart`

**Interfaces:**
- Produces:
  - `class CoachingMistake { const CoachingMistake({required this.mistake, required this.question, required this.fix}); final String mistake, question, fix; }`
  - `class Coaching { const Coaching({required List<String> setup, required List<String> steps, required String breathing, required List<String> cues, required List<CoachingMistake> mistakes, bool oneSided = false, bool startsWithLift = false, bool timerOnly = false}); }` (fields match the names)
  - `const Map<String, Coaching> kCoaching` in `coaching_library.dart`, spreading one const map per file (`strengthDumbbellCoaching`, `strengthBodyweightCoaching`, `strengthEquipmentCoaching`, `coreCoaching`, `mobilityCoaching`, `cardioCoaching`, `warmupCoaching`)

Sample entries (exact preset names): `Barbell Squat`, `Dumbbell Bench Press`, `Dumbbell Row` (`oneSided`, `startsWithLift`), `Push-Up`, `Wall Sit`, `Crunch` (`startsWithLift`), `Plank`, `Hip Flexor Stretch` (`oneSided`), `High Knees`, `Arm Circles`.

Style: setup 2-4 lines, steps 3-5, breathing one sentence, cues 1-2 of at most 40 characters, mistakes 2-4. Questions are worded so "yes" is good ("Did your heels stay down?").

- [ ] **Step 1: Write the failing test**

```dart
final presetNames = [
  ...warmupExercises, ...cardioExercises, ...strengthExercises,
  ...coreExercises, ...mobilityExercises,
].map((e) => e.name.value).toSet();

test('every coaching key is a real preset name', () {
  expect(kCoaching.keys.where((k) => !presetNames.contains(k)), isEmpty);
});

test('every record is complete and within limits', () {
  for (final e in kCoaching.entries) {
    final c = e.value;
    expect(c.setup.length, inInclusiveRange(2, 4), reason: e.key);
    expect(c.steps.length, inInclusiveRange(3, 5), reason: e.key);
    expect(c.breathing.trim(), isNotEmpty, reason: e.key);
    expect(c.cues.length, inInclusiveRange(1, 2), reason: e.key);
    expect(c.cues.every((q) => q.length <= 40), isTrue, reason: e.key);
    expect(c.mistakes.length, inInclusiveRange(2, 4), reason: e.key);
    for (final m in c.mistakes) {
      expect(m.question, endsWith('?'), reason: e.key);
      expect([m.mistake, m.fix].every((s) => s.trim().isNotEmpty), isTrue);
    }
  }
});

test('map spreads lose no entries to duplicate keys', () {
  final parts = [strengthDumbbellCoaching, strengthBodyweightCoaching,
    strengthEquipmentCoaching, coreCoaching, mobilityCoaching,
    cardioCoaching, warmupCoaching];
  expect(kCoaching.length, parts.fold(0, (n, m) => n + m.length));
});

test('the ten samples are present', () {
  expect(kCoaching.keys, containsAll(<String>[/* the ten names above */]));
});
```
(The comment in the last test is filled with the ten names listed above.)

- [ ] **Step 2:** `~/fvm/default/bin/flutter test test/data/coaching_test.dart` — FAIL, files missing.
- [ ] **Step 3:** Write the model, the seven maps and the ten entries.
- [ ] **Step 4:** Same command — PASS.
- [ ] **Step 5:** `git commit -m "feat: coaching model and sample entries"`

### Task 2: Practice and library logic

**Files:**
- Create: `lib/domain/practice_plan.dart`, `lib/domain/library_filter.dart`
- Test: `test/domain/practice_plan_test.dart`, `test/domain/library_filter_test.dart`

**Interfaces:**
- Consumes: `Coaching` (Task 1), `OwnedEquipment`, `formatWeight`, `isEligible`, `ExercisesTableData`.
- Produces:
  - `enum PracticeMode { paced, timer }`
  - `PracticeMode practiceMode({required String role, required bool isHold, required bool timerOnly})`
  - `enum PracticePhase { ready, lower, hold, lift, timed }`
  - `class PracticeStep { final PracticePhase phase; final int seconds; final int rep; }` (const; `rep` is 1-5 in paced steps, 0 otherwise; value equality)
  - `List<List<PracticeStep>> practiceScript({required PracticeMode mode, required bool oneSided, required bool startsWithLift, int timerSeconds = kTimerDefault})` — one inner list per side
  - `class PracticeCursor { const PracticeCursor(this.index, this.remaining); factory PracticeCursor.start(List<PracticeStep> steps); final int index, remaining; PracticeCursor? tick(List<PracticeStep> steps); }` — `tick` removes one second, moves to the next step when it hits 0, returns null when the side is done
  - Constants `kPracticeReps = 5, kReadySeconds = 5, kTimerDefault = 30, kTimerMin = 10, kTimerMax = 120, kTimerStep = 5`
  - `String? weightAdvice({required String equipment, required int requiredQty, required OwnedEquipment owned})`
  - `List<ExercisesTableData> filterExercises(List<ExercisesTableData> all, {String query = '', String? muscle, String? role, Map<String, int>? available})` — `available == null` means no equipment filter; result sorted by name, case-insensitive
  - `List<String> muscleOptions(List<ExercisesTableData> all)` and `List<String> splitMuscles(String csv)` (trimmed, non-empty)

`weightAdvice` copy:

| Case | Result |
|------|--------|
| dumbbells, lightest owned weight with count >= requiredQty, requiredQty 1 | `Use your 10 lb dumbbell, or no weight.` |
| same, requiredQty 2 | `Use your 10 lb dumbbells, or no weight.` |
| dumbbells, none qualifies or no weights recorded | `Use your lightest load, or no weight.` |
| barbell | `Use the lightest load, or an empty bar.` |
| kettlebell / medicine ball | `Use your lightest kettlebell.` / `Use your lightest medicine ball.` |
| resistance bands | `Use your lightest band.` |
| anything else (none, mat, chair, bench, pull-up bar, jump rope, doorframe, sturdy table) | null |

- [ ] **Step 1: Failing tests**, at least:
  - `practiceMode`: strength reps → paced; core reps → paced; strength hold → timer; strength `timerOnly` → timer; mobility, cardio, warmup → timer.
  - Paced script, lower-first: one side; first step `ready 5`; then `(lower,3,1),(hold,1,1),(lift,1,1)`; 16 steps; last rep 5.
  - `startsWithLift`: order per rep is lift 1, hold 1, lower 3.
  - `oneSided` → two identical lists, each starting with `ready`.
  - Timer script: `[ready 5, timed 30]`; `timerSeconds: 3` clamps to 10 and `500` clamps to 120.
  - Cursor: on `[ready 5, timed 10]`, five ticks give index 1 remaining 10; fifteen ticks give null.
  - `weightAdvice`: every table row, plus owned `{4.54: 1, 11.34: 2}` with requiredQty 2 → `Use your 25 lb dumbbells, or no weight.`, and a kg-unit profile formats in kg.
  - `filterExercises`: query is case-insensitive and trimmed; `muscle: 'back'` matches `'back,biceps'` but `muscle: 'ham'` matches nothing; filters combine; `available: {}` keeps only `none` equipment; one owned dumbbell excludes a requiredQty-2 move; sorted.
- [ ] **Step 2:** `~/fvm/default/bin/flutter test test/domain/practice_plan_test.dart test/domain/library_filter_test.dart` — FAIL.
- [ ] **Step 3:** Implement. Use `isEligible` for `available`.
- [ ] **Step 4:** PASS.
- [ ] **Step 5:** `git commit -m "feat: practice script and library filter logic"`

### Task 3: Library tab

**Files:**
- Create: `lib/providers/library_providers.dart`, `lib/screens/library/library_screen.dart`
- Modify: `lib/router.dart` (shell route `/library`; fifth destination "Library", `Icons.menu_book_outlined` / `Icons.menu_book`; add to BOTH the `index` switch and `paths`)
- Test: `test/screens/library_screen_test.dart`, `test/screens/render_matrix_test.dart`

**Interfaces:**
- Consumes: Task 2 filter functions, `DifficultyBadge`, `userProfileProvider`, `OwnedEquipment.decode(...).eligibilityCounts`.
- Produces: `libraryExercisesProvider` (`FutureProvider<List<ExercisesTableData>>`); `LibraryScreen`; tapping a row does `context.push('/library/${e.id}')`.

Keys: `library-search`, `library-muscle`, `library-type`, `library-only-mine` (SwitchListTile "Only what I can do", on initially), `library-row-<id>`. Dropdowns have an "All muscles" / "All types" choice. Empty state: `No exercises match.` and a `Clear filters` button that clears search and both dropdowns **and turns the switch off**. Lazy list. Loading shows a spinner; a load error shows `Couldn't load exercises.` with Retry and is `debugPrint`ed.

- [ ] **Step 1: Failing tests** (use `seededDb` + `pumpScreen`; `testProfile` owns nothing):
  - Starts filtered: `Push-Up` findable by search, `Barbell Squat` is not.
  - Switch off, search `barbell squat` → one row.
  - Search `zzz` → `No exercises match.`; tap `Clear filters` → rows return, search field empty, switch off.
  - Router test: the nav bar has 5 destinations, tapping "Library" lands on `/library` with it selected.
  - Matrix group over `kScreenMatrix` and `kShortScreenMatrix`, `shell: true`, `shellPath: '/library'`, shot `library-<tag>`, no layout exceptions.
- [ ] **Step 2:** Run those two files — FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** PASS. Open the 360x640x1.3 PNG and check the five nav labels are not clipped.
- [ ] **Step 5:** `git commit -m "feat: exercise library tab"`

### Task 4: Exercise page

**Files:**
- Create: `lib/screens/library/exercise_detail_screen.dart`
- Modify: `lib/router.dart` (`/library/:id` outside the shell)
- Test: `test/screens/exercise_detail_screen_test.dart`, matrix file

**Interfaces:**
- Consumes: `libraryExercisesProvider`, `kCoaching`, `CyberPanel`, `DifficultyBadge`, `splitMuscles`.
- Produces: `ExerciseDetailScreen({required int exerciseId, Map<String, Coaching> coaching = kCoaching})`; the Practice button (key `start-practice`) does `context.push('/library/$exerciseId/practice')`.

Content order: name, muscles, equipment, difficulty; safety copy; Setup, Movement steps, Breathing, Key cues, Common mistakes (mistake then fix); `Harder version: <name>` (key `harder-version`) pushing that exercise's page, hidden when `progressesTo` is null or matches no exercise; Practice button pinned at the bottom. No record: show `instructions`, no Practice button. Unknown or non-numeric id (route parses with `int.tryParse(...) ?? -1`): `Exercise not found.`

- [ ] **Step 1: Failing tests:** sample exercise shows all five headings, safety copy and Practice; `coaching: const {}` shows the DB instructions and no `start-practice`; id `-1` shows `Exercise not found.`; Push-Up's harder-version link (if `progressesTo` is set; otherwise pick any seeded exercise that has one) pushes the target id (assert via `router.routerDelegate.currentConfiguration.last.matchedLocation`). Matrix: sample page, shot `exercise-<tag>`.
- [ ] **Step 2:** FAIL. **Step 3:** Implement. **Step 4:** PASS.
- [ ] **Step 5:** `git commit -m "feat: exercise coaching page"`

### Task 5: Beep and keep-awake

**Files:**
- Create: `lib/services/practice_cues.dart`
- Modify: `android/app/src/main/kotlin/com/sergi/workout_app/MainActivity.kt`
- Test: `test/services/practice_cues_test.dart`

**Interfaces:**
- Produces: `abstract class PracticeCues { Future<void> beep(); Future<void> keepAwake(bool on); }`; `class PlatformPracticeCues implements PracticeCues`; `final practiceCuesProvider = Provider<PracticeCues>(...)`. Channel `workout_app/practice`, methods `beep` (no args) and `keepAwake` (`bool` argument).

Dart catches `PlatformException` and `MissingPluginException`, `debugPrint`s them and returns normally. Kotlin: override `configureFlutterEngine` (call super); `beep` uses a lazily created `ToneGenerator(AudioManager.STREAM_MUSIC, 80).startTone(ToneGenerator.TONE_PROP_BEEP, 150)`, wrapped so a `RuntimeException` becomes `result.error("beep_failed", ...)`; `keepAwake` adds/clears `WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON`; release the tone generator in `onDestroy`; other methods `result.notImplemented()`.

- [ ] **Step 1: Failing tests** with `TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler`: both calls send the right method and argument; handler throwing `PlatformException` → both complete; no handler → both complete.
- [ ] **Step 2:** FAIL. **Step 3:** Implement Dart and Kotlin. **Step 4:** PASS, and `~/fvm/default/bin/flutter build apk --debug` succeeds (proves the Kotlin compiles).
- [ ] **Step 5:** `git commit -m "feat: practice beep and keep-screen-on"`

### Task 6: Practice session

**Files:**
- Create: `lib/screens/library/practice_screen.dart` (stage switching and setup), `practice_run_view.dart` (clock), `self_check_view.dart`
- Modify: `lib/router.dart` (`/library/:id/practice` outside the shell)
- Test: `test/screens/practice_screen_test.dart`, matrix file

**Interfaces:**
- Consumes: Tasks 1, 2, 5; `userProfileProvider` for `OwnedEquipment`.
- Produces: `PracticeScreen({required int exerciseId, Map<String, Coaching> coaching = kCoaching})`; `PracticeRunView({required List<List<PracticeStep>> sides, required List<String> cues, required VoidCallback onFinished})`; `SelfCheckView({required List<CoachingMistake> mistakes, required VoidCallback onAgain, required VoidCallback onDone})`.

Stages: **setup** (setup lines, `weightAdvice` if non-null, mode description, timer stepper `timer-minus` / `timer-plus` in timer mode, `Start`) → **run** → **self-check**.

Run view: phase word `GET READY` / `LOWER` / `HOLD` / `LIFT` / `GO` (timed non-hold) or `HOLD` (timed with `isHold`), pass the word choice in as needed; large countdown; `Rep n of 5` in paced mode; `Side 1 of 2` when two sides; cues; `Pause`/`Resume`; `End early` (→ self-check); mute toggle (key `mute`, not saved). One `Timer.periodic(1 s)` at most: always cancel before creating. Beep on each phase change and at side end, unless muted. Between sides: `Switch sides` with a `Start` button, no timer running. `keepAwake(true)` on entering, `keepAwake(false)` on dispose. Observe app lifecycle: any state other than `resumed` pauses; returning does not auto-resume. Store the cues object in `initState` so `dispose` does not use `ref`.

Self-check: each question with `Yes` / `No` (keys `check-<i>-yes`, `check-<i>-no`); `No` reveals the fix; `Practice again` → setup; `Done` → `context.pop()`. Both always enabled.

The safety line is visible on all three stages, outside the scroll area. Back leaves from any stage without a confirm.

- [ ] **Step 1: Failing tests** with a `FakeCues` that records calls; drive time with `t.pump(const Duration(seconds: 1))`:
  - Safety line present in setup, run and self-check.
  - `Dumbbell Row` with weights `{4.54: 2}` in the profile shows `Use your 10 lb dumbbell, or no weight.`
  - Start → `GET READY`; after 5 s → paced first word (`LIFT` for Dumbbell Row, `LOWER` for Barbell Squat).
  - Full two-sided run reaches `Switch sides`; 10 s there changes nothing; Start → second side → self-check.
  - `No` shows that fix; `Yes` does not.
  - Pause stops the countdown; double-tapping Start/Resume still advances one second per second.
  - `t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused)` then 10 s: countdown unchanged, beep count unchanged; after `resumed` still shows `Resume`.
  - Pop mid-run: `keepAwake(false)` recorded, then 10 s adds no beeps and no pending-timer failure.
  - Muted: no beeps.
  - **Database unchanged:** snapshot `{for (final tb in db.allTables) tb.actualTableName: (await db.select(tb).get()).map((r) => r.toString()).toList()}` before and after a full run with self-check and Done (inside `t.runAsync`); `expect(after, before)`.
  - Matrix: setup, run and self-check, shots `practice-<stage>-<tag>`, using the entry with the longest text.
- [ ] **Step 2:** FAIL. **Step 3:** Implement. **Step 4:** PASS; look at the three 360x640x1.3 PNGs.
- [ ] **Step 5:** `git commit -m "feat: practice session"`

### Task 7: Sample build and review gate

- [ ] **Step 1:** `~/fvm/default/bin/flutter test` all pass; `~/fvm/default/bin/flutter analyze` shows no new issues beyond the 8 existing infos.
- [ ] **Step 2:** `~/fvm/default/bin/flutter build apk --release --split-per-abi`.
- [ ] **Step 3:** Tick the vault `tasks.md` line for screens and samples; commit and push the vault.
- [ ] **Step 4: STOP.** Ask Sergi to install and try the ten samples (offer to serve the APK over Tailscale): wording, pace, beep audibility, screen staying awake, backgrounding. Do not start Task 8 until Sergi approves the style.

### Task 8: Remaining coaching entries (only after the gate)

**Files:** the seven coaching files; `test/data/coaching_test.dart`.

- [ ] **Step 1: Add the failing test:** `expect(presetNames.difference(kCoaching.keys.toSet()), isEmpty);`
- [ ] **Step 2:** FAIL listing about 120 names.
- [ ] **Step 3:** Write entries in the approved style, one commit per file. Set `oneSided`, `startsWithLift`, `timerOnly` per move. Entries must agree with the preset's `instructions`, equipment and `isHold`. Update any test that relied on a non-sample lacking coaching. Re-read each file once for wrong or unsafe advice, and report the flag assignments to Sergi.
- [ ] **Step 4:** Full suite and analyze pass.
- [ ] **Step 5:** Final commit; rebuild the APK; update the vault.
