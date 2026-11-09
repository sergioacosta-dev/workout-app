# Look and Workout Flow Implementation Plan (Slice 2 of 3)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restyle the app to the approved dark look and rebuild the in-workout flow (rep stepper, "Last time", rest ring, quit-keeps-sets, new home and summary), with no database schema change.

**Architecture:** One theme file defines palette and fonts; small stateless widgets (`SetDots`, `SegmentBar`, `RepStepper`, `RestView`) carry the new interaction pieces and are widget-tested alone; screens are rewritten to compose them. New data comes from read-only `SessionDao` queries plus one write (`finishEarly`). Logic that is not a widget (week dots) is a pure function.

**Tech Stack:** Flutter (SDK via `$HOME/fvm/default/bin/flutter`), Riverpod 3, Drift, go_router, flutter_test widget tests with an in-memory DB.

**Spec:** `/mnt/d/AI_setup/vaults/Projects_Vault/projects/mobile-apps/workout-app/plan.md`, section "Design: Variety, programs and UI redesign", builder's calls 8 to 11. Approved mockups: claude.ai artifact `RcXRTuTyEhQm4pq86rwdY7`. Out of this slice: Program entry points, Push/Pull/Legs focus chips, "Next time" progression nudge and "reps vs last" delta (slice 3, need programs/progression); superset and circuit session styles (slice 2b, need a different run mode).

## Global Constraints

- Flutter commands run as `export PATH=$HOME/fvm/default/bin:$PATH` then `flutter ...`. Baseline: 115 tests pass, `flutter analyze` shows 13 infos; add none.
- `AppDatabase.schemaVersion` stays 3. No new tables or columns.
- Palette (verbatim): ink `0xFF0F131B`, card `0xFF1A202C`, card raised `0xFF232B3A`, muted text `0xFF8C95A6`, accent `0xFFFF6A3D`, on-accent `0xFF1A0A04`, ok green `0xFF4CC38A`. Dark is the designed theme; light is generated from the same accent.
- Fonts: Barlow Condensed (display: headings and big numbers) and Barlow (body), bundled as assets, no runtime network fetch. Source files from `https://raw.githubusercontent.com/google/fonts/main/ofl/` (SIL OFL); record each file's URL and SHA-256 in `assets/fonts/README.md` and ship the license text as `assets/fonts/OFL.txt`.
- No hardcoded `Colors.red/green/blue/orange/grey` in screens or widgets touched by this slice; use `Theme.of(context).colorScheme`.
- Every screen must lay out without overflow at 320 px width and text scale 1.3.
- Every tappable control is at least 48 x 48 logical px.
- Commit messages: `type: description`, ASCII hyphens only, no em-dashes.

## Review Focus

- Quit mid-workout with zero logged sets leaves no session row; with at least one set the session is completed and appears in history.
- Rest countdown: skipping, finishing, or leaving the screen never leaves a running timer or calls `setState` after dispose; plus/minus 15 s clamps to 0 and 600; a second rest starting right after a skip does not double-tick.
- Rep stepper prefill: exercise with no history starts at the prescription's reps (minimum 1); last-time reps null (a hold) shows hold seconds and no stepper; stepper never goes below 1 or above 99.
- Hold exercises: no rep stepper, "Hold for Ns" shown, Done still logs a set.
- Long routine and exercise names (60 characters) wrap or ellipsize without overflow at 320 px.
- Light theme is readable (text and buttons keep contrast) and the app builds in both themes.
- Empty states: Home with no sessions (week dots all unlit, no "Repeat last"), History with none, Summary for a missing session id.
- A History row whose routine was deleted shows "Workout" instead of failing.

---

### Task 1: Fonts and theme

**Files:**
- Create: `assets/fonts/` (BarlowCondensed-SemiBold.ttf, BarlowCondensed-Bold.ttf, Barlow-Regular.ttf, Barlow-Medium.ttf, Barlow-Bold.ttf, OFL.txt, README.md)
- Modify: `pubspec.yaml` (fonts section), `lib/theme/app_theme.dart`, `lib/app.dart` only if the theme calls need changing
- Test: `test/theme/app_theme_test.dart`

**Interfaces:**
- Produces: `AppTheme.light()` and `AppTheme.dark()` (unchanged names, `ThemeData`), and `abstract final class AppPalette` with the seven constants above as `static const Color` named `ink`, `card`, `cardRaised`, `mute`, `accent`, `onAccent`, `ok`.
- Dark `ColorScheme`: surface `ink`, surfaceContainer `card`, surfaceContainerHighest `cardRaised`, primary `accent`, onPrimary `onAccent`, tertiary `ok`, onSurfaceVariant `mute`. Light scheme: `ColorScheme.fromSeed(seedColor: accent)` with a light neutral surface. Theme `fontFamily: 'Barlow'`; `displayLarge..headlineSmall` and `titleLarge` use `BarlowCondensed` bold. Set `FilledButtonTheme` (min height 52, radius 14), `CardTheme` (radius 16, no elevation, card color), `NavigationBarTheme` (indicator accent at 20% opacity).

- [ ] **Step 1: Write the failing tests** in `test/theme/app_theme_test.dart`: `dark theme uses the approved palette` (primary equals `AppPalette.accent`, scaffold background equals `AppPalette.ink`); `headlines use the condensed font` (`textTheme.headlineMedium.fontFamily == 'BarlowCondensed'`, `bodyMedium.fontFamily == 'Barlow'`); `light theme builds with the same accent family` (brightness is light, primary is not null); `fonts are declared in the manifest` (read `pubspec.yaml`, assert it contains `family: Barlow` and `family: BarlowCondensed`).
- [ ] **Step 2: Run** `flutter test test/theme/app_theme_test.dart`. Expected: FAIL.
- [ ] **Step 3: Download the five font files and the license** into `assets/fonts/` with `curl -fsSL`; check each file is over 50 KB; write each URL and `sha256sum` into `assets/fonts/README.md`. Declare the two families in `pubspec.yaml` (Barlow weights 400, 500, 700; BarlowCondensed weights 600, 700).
- [ ] **Step 4: Implement** `AppPalette` and the two `ThemeData` builders as specified.
- [ ] **Step 5: Run** `flutter test` and `flutter analyze`. Expected: all PASS, no new infos.
- [ ] **Step 6: Commit** `git add assets pubspec.yaml lib/theme test/theme` then `git commit -m "feat: bundle Barlow fonts and apply the dark theme"`.

### Task 2: Session queries

**Files:**
- Modify: `lib/data/daos/session_dao.dart`
- Test: `test/data/session_dao_test.dart`

**Interfaces:**
- Produces on `SessionDao`:
  - `class LastPerformance { const LastPerformance({required this.sets, this.reps, this.weightKg, this.holdSec}); final int sets; final int? reps; final double? weightKg; final int? holdSec; }` (top-level in the dao file)
  - `Future<LastPerformance?> lastPerformance(int exerciseId, {required int excludeSessionId})`: from the most recent session that has a completed time, is not `excludeSessionId`, and contains sets for the exercise; `sets` is the count of that exercise's sets in it, `reps`, `weightKg` and `holdSec` come from its highest `setNumber`.
  - `Future<void> finishEarly(int sessionId)`: if the session has at least one logged set, set `completedAt` to now; otherwise delete the session row.
  - `Future<Set<DateTime>> trainedDaysSince(DateTime since)`: local-midnight dates of completed sessions with `startedAt >= since`.
  - `Future<int> completedCountSince(DateTime since)`.
  - `Future<WorkoutSessionsTableData?> lastCompletedSession()`: newest by `startedAt`.

- [ ] **Step 1: Write failing tests** (use the file's existing setup; log sets with `logSet`): `lastPerformance returns the latest finished session's sets and last set values` (two finished sessions, expect the newer one's values); `lastPerformance ignores the excluded and unfinished sessions`; `lastPerformance is null for an exercise never done`; `finishEarly completes a session that has a set`; `finishEarly deletes a session with no sets` (`getSession` returns null); `trainedDaysSince returns one local date per day even with two sessions that day`; `completedCountSince counts only completed sessions`; `lastCompletedSession returns null when none`.
- [ ] **Step 2: Run** `flutter test test/data/session_dao_test.dart`. Expected: FAIL (methods missing).
- [ ] **Step 3: Implement the six members** with Drift queries; no schema change, no generated-code change expected (run `dart run build_runner build --delete-conflicting-outputs` only if analyze reports stale generated code).
- [ ] **Step 4: Run** `flutter test` and `flutter analyze`. Expected: PASS, no new infos.
- [ ] **Step 5: Commit** `git add lib/data/daos test/data/session_dao_test.dart` then `git commit -m "feat: session queries for last performance, early finish and activity"`.

### Task 3: Interaction widgets

**Files:**
- Create: `lib/widgets/rep_stepper.dart`, `lib/widgets/set_dots.dart`, `lib/widgets/segment_bar.dart`
- Test: `test/widgets/rep_stepper_test.dart`, `test/widgets/set_dots_test.dart`, `test/widgets/segment_bar_test.dart`

**Interfaces:**
- Produces:
  - `RepStepper({super.key, required int value, required ValueChanged<int> onChanged, int min = 1, int max = 99, String label = 'reps'})`: minus and plus buttons (each at least 48 x 48, tooltips "Fewer" and "More"), big centered value in the display font, label below; minus disabled at `min`, plus at `max`.
  - `SetDots({super.key, required int total, required int current})`: `current` is 1-based; dots before it are filled with the ok color, the current one is outlined with the accent, the rest are plain; each dot carries a `Semantics(label: 'Set N of total')`.
  - `SegmentBar({super.key, required int total, required int current})`: `current` is 0-based; segments before it use accent, the current one uses the foreground color, the rest raised card color.

- [ ] **Step 1: Write failing widget tests:** stepper: tapping plus calls `onChanged(value + 1)`, tapping minus calls `onChanged(value - 1)`, minus is disabled at `min` and plus at `max` (no call), the displayed text equals `value`; dots: for total 3, current 2 finds exactly 1 filled, 1 current, 1 plain (expose via `Key('dot-done')`, `Key('dot-current')`, `Key('dot-todo')`); segment bar: total 6, current 2 finds 2 done, 1 current, 3 todo (same key scheme with `seg-`). Pump each in a `MaterialApp(theme: AppTheme.dark(), ...)`.
- [ ] **Step 2: Run** the three files. Expected: FAIL.
- [ ] **Step 3: Implement** the three widgets using theme colors only (`colorScheme.primary`, `tertiary`, `surfaceContainerHighest`).
- [ ] **Step 4: Run** `flutter test` and `flutter analyze`. Expected: PASS, no new infos.
- [ ] **Step 5: Commit** `git add lib/widgets test/widgets` then `git commit -m "feat: rep stepper, set dots and segment bar widgets"`.

### Task 4: Rest view

**Files:**
- Create: `lib/widgets/rest_view.dart`
- Test: `test/widgets/rest_view_test.dart`

**Interfaces:**
- Produces: `const kRestStepSec = 15;` `const kRestMaxSec = 600;` and `RestView({super.key, required int totalSec, required String nextTitle, String? nextHint, required VoidCallback onDone})`: a `StatefulWidget` that owns one `Timer.periodic(1s)`, cancelled in `dispose` and when `onDone` fires; shows a progress ring (painted with `CustomPainter`, track raised card, arc accent) with the remaining seconds in the display font inside it, "-15s" and "+15s" buttons, a "Next" card with `nextTitle` and `nextHint`, and a "Skip rest" button. Reaching 0 or tapping skip calls `onDone` exactly once. Plus/minus change the remaining seconds, clamped to 0..`kRestMaxSec`; plus also raises the ring's total if remaining would exceed it.

- [ ] **Step 1: Write failing widget tests** (use `tester.pump(const Duration(seconds: 1))`): `counts down once per second`; `calls onDone exactly once at zero`; `skip calls onDone once and stops ticking` (pump 3 more seconds, still one call); `-15s clamps at zero and calls onDone` ; `+15s adds fifteen and never exceeds 600`; `dispose cancels the timer` (replace the widget with `SizedBox`, pump 5 s, no exception, no extra calls); `shows the next set title and hint`.
- [ ] **Step 2: Run** `flutter test test/widgets/rest_view_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** `RestView`. Guard every `setState` with `mounted`.
- [ ] **Step 4: Run** `flutter test` and `flutter analyze`. Expected: PASS, no new infos.
- [ ] **Step 5: Commit** `git add lib/widgets/rest_view.dart test/widgets/rest_view_test.dart` then `git commit -m "feat: rest ring view with adjustable cancelable timer"`.

### Task 5: Active workout screen

**Files:**
- Modify: `lib/screens/workout/active_workout_screen.dart`
- Test: `test/screens/active_workout_screen_test.dart`

**Interfaces:**
- Consumes: `RepStepper`, `SetDots`, `SegmentBar`, `RestView` (Tasks 3 and 4); `SessionDao.lastPerformance`, `finishEarly`, `logSet` (Task 2). Keep the public constructor `ActiveWorkoutScreen({required int routineId})` and the route unchanged.
- Behavior to implement: app bar shows close button, routine name and elapsed time as `mm:ss` (updated each second by a `Timer` cancelled on dispose); `SegmentBar` of exercises; exercise name in the display font, muscle group line, `SetDots` for sets, instructions behind an info toggle; a "Last time" card (`"3 x 8 reps"`, or `"30s hold"` for holds, plus weight when present) shown only when `lastPerformance` is non-null; non-hold exercises show `RepStepper` prefilled with the previous set's reps, else last-time reps, else the routine row's `reps`, else 8, never below 1; an optional weight field shown only when the exercise's equipment is not `none`; hold exercises show "Hold for Ns" and no stepper; the primary button reads "Done set N", or "Finish workout" on the last set of the last exercise; after a non-final set, `RestView(totalSec: restSec, nextTitle: 'Name · set N', nextHint: 'Aim for R+ reps' or null)` replaces the exercise view. Quit dialog: "Keep going" or "End workout"; End calls `finishEarly` and then `context.go('/')`. Keep the existing reps and weight validation snackbars and the DB error snackbar. The old `_runRest` delay loop is deleted.

- [ ] **Step 1: Write failing widget tests** (override `databaseProvider` with `AppDatabase.forTesting(NativeDatabase.memory())`, seed exercises, create a routine with two exercises via `routineDao`, wrap in a `GoRouter` with `/` and `/summary/:sessionId` stubs, surface 320 x 700): `shows last time from a previous finished session and prefills the stepper`; `hides the last-time card with no history`; `done set advances the set dots and shows the rest view`; `skipping rest returns to the exercise view`; `hold exercise shows hold text and no stepper`; `quit after one logged set completes the session` (query `getSession(...).completedAt` not null); `quit with zero sets deletes the session`; `finishing the last set navigates to the summary`; `renders without overflow at text scale 1.3`.
- [ ] **Step 2: Run** `flutter test test/screens/active_workout_screen_test.dart`. Expected: FAIL.
- [ ] **Step 3: Rewrite the screen** to the behavior above, keeping `_init` loading and `_logAndAdvance` persistence semantics. Split any private widget over about 80 lines into its own file under `lib/screens/workout/` only if the screen file passes 400 lines.
- [ ] **Step 4: Run** `flutter test` and `flutter analyze`. Expected: PASS, no new infos.
- [ ] **Step 5: Commit** `git add lib/screens/workout test/screens/active_workout_screen_test.dart` then `git commit -m "feat: redesigned workout screen with last time, stepper and rest ring"`.

### Task 6: Summary screen

**Files:**
- Modify: `lib/screens/workout/session_summary_screen.dart`
- Test: `test/screens/session_summary_screen_test.dart`

**Interfaces:**
- Consumes: `getSession`, `getSetsForSession`, `completedCountSince` (Task 2). Public constructor `SessionSummaryScreen({required int sessionId})` unchanged.
- Behavior: green check in the ok color, "Nice work" headline in the display font, three stat tiles (minutes, sets, total reps = sum of non-null reps), a "This month" row showing the completed-session count since the first of the current month that navigates to `/history`, and a "Done" button that goes to `/`. A missing session id shows a short "Workout not found" message with the Done button, not a spinner forever.

- [ ] **Step 1: Write failing widget tests:** `shows minutes, sets and total reps for a finished session`; `shows the monthly count`; `missing session id shows not-found and a Done button`; `fits at 320 px width and text scale 1.3`.
- [ ] **Step 2: Run** the file. Expected: FAIL.
- [ ] **Step 3: Implement** the screen.
- [ ] **Step 4: Run** `flutter test` and `flutter analyze`. Expected: PASS, no new infos.
- [ ] **Step 5: Commit** `git add lib/screens/workout/session_summary_screen.dart test/screens` then `git commit -m "feat: redesigned session summary"`.

### Task 7: Home screen

**Files:**
- Create: `lib/domain/week_dots.dart`, `lib/providers/activity_providers.dart`
- Modify: `lib/screens/home/home_screen.dart`, `lib/widgets/routine_card.dart`, `lib/widgets/difficulty_badge.dart`
- Test: `test/domain/week_dots_test.dart`, `test/screens/home_screen_test.dart`

**Interfaces:**
- Produces:
  - `class WeekDay { const WeekDay({required this.label, required this.trained, required this.isToday}); final String label; final bool trained; final bool isToday; }` and `List<WeekDay> weekDots(Set<DateTime> trainedDays, DateTime today)`: seven entries Monday first, labels `M T W T F S S`, `trained` true when the set contains that calendar day (compare year, month, day only), `isToday` for `today`'s day.
  - `final weekActivityProvider = FutureProvider<List<WeekDay>>` (this week's Monday through Sunday, using `trainedDaysSince`) and `final lastWorkoutProvider = FutureProvider<({RoutinesTableData routine, DateTime when})?>` (from `lastCompletedSession` and `getRoutineById`; null when none or the routine was deleted).
- Home layout (top to bottom): greeting "Good morning|afternoon|evening" by local hour, profile avatar button to `/profile`; week dots with caption "N of M sessions this week" is NOT required, show only the dots; hero card "New workout" with a "Generate" primary button to `/generate`; when `lastWorkoutProvider` has a value, a "Repeat last" card (routine name, minutes) that opens `/workout/<id>`; "Saved routines" list using the restyled `RoutineCard` (keep swipe-to-delete with confirm, the hidden-ids set, and invalidation as they are today), empty state text "No saved routines yet. Generate one and save it." The AppBar `+` and the duplicate "+ New" text button are removed. `DifficultyBadge` and `RoutineCard` use theme colors instead of `Colors.*`.

- [ ] **Step 1: Write failing tests:** `weekDots marks trained days and today` (Wednesday as today, Monday trained: entry 0 trained, entry 2 isToday, labels correct); `weekDots matches by calendar day regardless of time`; `weekDots handles Sunday as the last entry` (today is a Sunday); home widget tests with an in-memory DB and a stub profile: `shows the generate card and no repeat-last with no history`; `shows repeat-last after a completed session`; `shows saved routines and the empty state`; `swipe-delete still removes a routine after confirming`; `fits at 320 px and text scale 1.3`.
- [ ] **Step 2: Run** both files. Expected: FAIL.
- [ ] **Step 3: Implement** the pure function, the providers, and the screen and widget restyle. Providers must be invalidated when a session completes: invalidate `weekActivityProvider` and `lastWorkoutProvider` where the active screen completes or finishes a session (small edit in Task 5's file).
- [ ] **Step 4: Run** `flutter test` and `flutter analyze`. Expected: PASS, no new infos.
- [ ] **Step 5: Commit** `git add lib test` then `git commit -m "feat: redesigned home with week dots and repeat last"`.

### Task 8: Generate and review screens

**Files:**
- Modify: `lib/screens/generate/generate_screen.dart`, `lib/screens/generate/review_workout_screen.dart`, `lib/widgets/exercise_tile.dart`
- Test: `test/screens/generate_screen_test.dart`

**Interfaces:**
- Consumes: `defaultFormula({required String goal, required String time})`, `userProfileProvider`.
- Behavior: generate screen header "New workout"; a duration chip row `15 min, 30 min, 45 min, 60 min+` (the profile's `timePref` preselected, matching `defaultFormula`'s keys) that re-suggests the formula blocks when changed (discarding manual block edits, after nothing else); the existing equipment picker stays inside an expansion tile; the block editor moves into an expansion tile titled "Edit blocks" with the exercise count as subtitle; "Generate" is a full-width primary button. All fill, snackbar and navigation logic is unchanged. Review screen and `ExerciseTile` get card styling, the role label as a small chip, and theme colors only.

- [ ] **Step 1: Write failing widget tests** (override `userProfileProvider` with a stub profile, goal `Build muscle`, time `30 min`): `duration chip is preselected from the profile`; `choosing 45 min changes the block total to 10`; `block editor is collapsed by default and expands`; `generate stays disabled when the total is zero`; `fits at 320 px and text scale 1.3`.
- [ ] **Step 2: Run** the file. Expected: FAIL.
- [ ] **Step 3: Implement** the restyle and the chips.
- [ ] **Step 4: Run** `flutter test` and `flutter analyze`. Expected: PASS, no new infos.
- [ ] **Step 5: Commit** `git add lib test` then `git commit -m "feat: restyle generate and review screens with duration chips"`.

### Task 9: History, tools, and layout smoke test

**Files:**
- Modify: `lib/screens/history/history_screen.dart`, `lib/screens/tools/tools_screen.dart`
- Test: `test/screens/history_screen_test.dart`, `test/screens/layout_smoke_test.dart`

**Interfaces:**
- Behavior: history rows are cards with routine name (display font), a friendly date ("Today 7:41 PM", "Yesterday", else `Mon, Nov 3`), minutes, and set count; a row whose routine no longer exists shows "Workout"; empty state text stays. Tools screen replaces `Colors.red/green/blue` with theme colors (work = primary, rest = tertiary, done = onSurfaceVariant); behavior unchanged. `_formatDate` is replaced by a pure top-level `String friendlyDate(DateTime dt, DateTime now)` in `lib/domain/friendly_date.dart`.

- [ ] **Step 1: Write failing tests:** `friendlyDate formats today, yesterday and older dates` (fixed `now`); history: `deleted routine shows Workout`, `empty history shows the empty message`, `rows show minutes and sets`; smoke: pump Home, Generate, History and Tools in both `AppTheme.light()` and `AppTheme.dark()` at 320 x 640 and text scale 1.3 and assert `tester.takeException()` is null for every combination.
- [ ] **Step 2: Run** the files. Expected: FAIL.
- [ ] **Step 3: Implement** the history restyle, `friendlyDate`, and the tools color swap.
- [ ] **Step 4: Run** `flutter test` and `flutter analyze`. Expected: all PASS, no new infos.
- [ ] **Step 5: Commit** `git add lib test` then `git commit -m "feat: restyle history and tools; add layout smoke test"`.
