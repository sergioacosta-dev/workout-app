# Cyber Look and Stat System Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Reskin the whole app to the approved Hazard Amber look, fix the Tools-page layout problem, and add a six-stat RPG system (derived from logged sets) shown on a body map that also biases the workout generator toward weak spots.

**Architecture:** A pure-Dart stat engine turns completed `session_sets` (joined to `exercises`) into six 0-100 stats with exponential decay; nothing new is stored (schema stays v3). A screenshot harness built on widget tests renders every screen at phone sizes to PNG and fails on any layout overflow, which drives the reskin loop. A new Stats tab, a Home alert and a small generator bonus consume the engine through one Riverpod provider.

**Tech Stack:** Flutter (via `~/fvm/default/bin/flutter`, written `flutter` below), Riverpod 3, Drift 2.x, go_router, flutter_test.

**Spec:** Projects Vault `projects/mobile-apps/workout-app/plan.md`, section "Cyber look and stat system" (including "Calls made after the builder check"). Palette and shapes: mockup artifact `SH75WWwgxbENvxNtS2braK`, copied into the repo in Task 1.

## Global Constraints

- Schema stays at v3: no new tables or columns; no new pub packages (fonts are assets only).
- Palette tokens (Hazard Amber): background `#100C08`, panel `#1C150D`, line `#5A4020`, primary `#FFB000`, secondary `#FF6A3D`, warning `#FF3355`, text `#FFEACB`, muted `#B39A73`. Dark only: the light theme is removed.
- Fonts bundled as assets: keep Barlow Condensed (display) and Barlow (body); add one OFL monospace face (Share Tech Mono) for data.
- Six stats, 0-100: PUSH, PULL, LEGS, CORE, STAM, FLEX. "Weak" means below 35.
- Set value: `reps x (1 + weightKg / 20)`; a hold is `holdSec / 3` reps-equivalent; null values count as 0. Each stat has its own scale constant so a typical week of its own work lands near 50.
- Stat mapping: role first (cardio -> STAM, mobility -> FLEX, core -> CORE); strength and warmup use muscle tags: chest/shoulders/triceps -> PUSH, back/lats/biceps -> PULL, quads/glutes/hamstrings/calves/legs/hips/hip flexors -> LEGS, lower back -> CORE, full body -> PUSH, PULL, LEGS a third each. Several mapped tags split effort evenly; unmapped tags are ignored.
- Only completed sets from sessions with `completedAt` set count; age comes from the session's `completedAt`; the engine takes an injectable `now`.
- All 202 existing tests keep passing and `flutter analyze` stays clean after every task. Do not push.
- Work on a branch `feat/cyber-stats` cut from `main`.

## Review Focus

1. Empty history: Stats screen, Home alert and generator bias show a designed "no data yet" state with no NaN or division by zero (Tasks 8, 10, 11).
2. Custom or unmapped exercises (free-text tags that map to nothing, including instruction-text leaking into tags): ignored, never a crash (Task 7).
3. A session with no completed sets or no `completedAt` (finished early with nothing logged, still running): contributes nothing (Task 9).
4. Sets with null reps, weight or hold: value 0, not NaN (Task 8).
5. A set dated after `now` (clock change): age clamped to 0, so it cannot inflate a stat (Task 8).
6. Large text and narrow phones: every screen lays out at 360/400/430 wide with text scale 1.0 and 1.3 (Tasks 1, 3-6, 11).

## Review loop protocol (used by Tasks 3, 4, 5, 6, 11)

For each screen in the task: run the render matrix test (Task 1), open the PNGs it writes under `build/screens/` with the Read tool, then fix whatever is wrong and re-run. A round checks: no overflow or other exception, no leftover Material defaults (teal, white outlines, light surfaces), contrast and legibility of text on panels, consistent spacing, and fit with the Hazard Amber look in the mockup. Stop when a round finds nothing or after 4 rounds per screen; if round 4 still finds problems, list them in the task report instead of continuing.

## File Structure

- `lib/theme/app_theme.dart`: palette, dark ThemeData only.
- `lib/widgets/cyber_panel.dart`, `lib/widgets/hazard_banner.dart`: shared panel and warning banner.
- `lib/widgets/body_map.dart`: front-view body diagram.
- `lib/domain/stat_mapping.dart`: `StatKind`, exercise -> stat weights.
- `lib/domain/stat_engine.dart`: set value, decay, stats, level, weak list, weakness for the generator.
- `lib/providers/stats_provider.dart`: `statsProvider`.
- `lib/screens/stats/stats_screen.dart`: Stats tab.
- `test/support/screen_harness.dart`, `test/screens/render_matrix_test.dart`: screenshot harness.

---

### Task 1: Screenshot harness and Tools-page reproduction

**Files:**
- Create: `test/support/screen_harness.dart`, `test/screens/render_matrix_test.dart`, `docs/design/cyber-stats-mockup.html` (copy of `/tmp/claude-1000/-home-sergi-Projects-03-projects-active-workout-app/b07801a2-01a2-49e9-a994-5c9a627ea8ce/scratchpad/cyber-directions.html`; if that file is gone, fetch the artifact `SH75WWwgxbENvxNtS2braK` with the Artifact tool's read action)
- Modify: `.gitignore` (add `build/screens/`; `build/` is probably already ignored, check first)

**Interfaces:**
- Produces: `Future<void> loadAppFonts()` (registers every font family declared in `pubspec.yaml` with `FontLoader` from `rootBundle`, so renders use Barlow, not the blocky test font); `Future<void> pumpScreen(WidgetTester t, Widget screen, {required AppDatabase db, Size size = const Size(400, 800), double textScale = 1.0, String? shot})` (builds the screen in `ProviderScope` with `databaseProvider` overridden and a profile like `layout_smoke_test.dart`, pumps, asserts `t.takeException()` is null, and when `shot` is given writes `build/screens/<shot>.png` via a `RepaintBoundary` and `runAsync`); `const kScreenMatrix = [(360.0, 1.0), (400.0, 1.0), (430.0, 1.0), (360.0, 1.3), (400.0, 1.3)]`.
- Produces test groups, one per screen, that task 3-6 and 11 extend.

- [ ] **Step 1: Write the harness test.** In `render_matrix_test.dart`: `testWidgets('harness writes a non-empty PNG for Home', ...)` renders `HomeScreen` with a seeded in-memory db at 400x800 and asserts `File('build/screens/home.png').lengthSync() > 5000`. Then, for the Tools screen, one test per matrix entry for each of these states: drill timer idle; drill timer running in the work phase; stretch tab with six items including one 40-character name. The running and stretch states are set through the providers the tab already uses (read `tools_screen.dart` to see how; add `@visibleForTesting` access only if a state cannot otherwise be reached).
- [ ] **Step 2: Run to see the baseline.** Run `flutter test test/screens/render_matrix_test.dart`. Expected: harness test passes; some Tools matrix entries may fail with a RenderFlex overflow. Record exactly which (state, width, scale) fail and the overflow message: that is the user's Tools bug. If none fail, say so in the report, keep the tests, and also look at the PNGs for clipped or misaligned content.
- [ ] **Step 3: Implement `loadAppFonts`, `pumpScreen`, `kScreenMatrix`** in `test/support/screen_harness.dart`, reusing the profile and db setup from `test/screens/layout_smoke_test.dart` rather than copying it (extract into the harness and have the smoke test import it).
- [ ] **Step 4: Run the full suite.** `flutter test` and `flutter analyze`. Expected: only the Tools matrix entries recorded in Step 2 fail; everything else passes. Mark those entries with `skip: 'fixed in Task 3'` so the branch stays green.
- [ ] **Step 5: Commit** (`test: add screenshot harness and Tools matrix`).

### Task 2: Hazard Amber theme, mono font, shared widgets

**Files:**
- Create: `assets/fonts/ShareTechMono-Regular.ttf`, `lib/widgets/cyber_panel.dart`, `lib/widgets/hazard_banner.dart`, `test/widgets/cyber_panel_test.dart`
- Modify: `lib/theme/app_theme.dart`, `lib/app.dart`, `pubspec.yaml`, `assets/fonts/README.md`, `test/theme/app_theme_test.dart`, `test/screens/layout_smoke_test.dart`, `test/screens/render_matrix_test.dart` (dark only)

**Interfaces:**
- Produces: `AppPalette` constants `ink, card, cardRaised, line, accent, secondary, warn, text, mute, ok` (values per Global Constraints; `ok` stays green for success and rest states); `AppTheme.dark()` only (delete `light()`); `AppTheme.mono` (font family name `'ShareTechMono'`); `CyberPanel({required Widget child, EdgeInsets padding = EdgeInsets.all(12), Color? rule})` (panel fill, 1px line border, 3px left rule in `rule ?? accent`); `HazardBanner({required Widget child})` (warn-colored border, diagonal stripe background at about 12% opacity).

- [ ] **Step 1: Write failing tests.** `app_theme_test.dart`: dark primary is `0xFFFFB000`, scaffold background `0xFF100C08`, secondary is not `0xFF03DAC6`, outline is not white, `AppTheme.mono == 'ShareTechMono'`, headline font is `BarlowCondensed`; remove the light-theme test. `cyber_panel_test.dart`: pumping a `CyberPanel` finds its child, and its left rule is `AppPalette.accent` by default and the given color when `rule` is set.
- [ ] **Step 2: Run them; expect failures** (old palette, `light()` still referenced).
- [ ] **Step 3: Add the font.** Download Share Tech Mono Regular from `https://raw.githubusercontent.com/google/fonts/main/ofl/sharetechmono/ShareTechMono-Regular.ttf`, record URL and SHA-256 in `assets/fonts/README.md` like the existing rows, register family `ShareTechMono` in `pubspec.yaml`, and add its OFL notice if it differs from `OFL.txt`.
- [ ] **Step 4: Implement** the palette, dark-only `AppTheme.dark()` (card theme with line border and no light shadows; `NavigationBarTheme` with amber indicator; filled button keeps the explicit `minimumSize` pattern the code already uses), `CyberPanel`, `HazardBanner`. In `app.dart` replace the `theme`/`darkTheme` pair with `theme: AppTheme.dark()` and `themeMode: ThemeMode.dark`. Update the smoke and matrix tests to dark only.
- [ ] **Step 5: Run `flutter test` and `flutter analyze`.** Expected: all pass (remaining skips from Task 1 aside).
- [ ] **Step 6: Commit** (`feat: hazard amber theme, mono font, panel widgets`).

### Task 3: Tools page fix and restyle

**Files:**
- Modify: `lib/screens/tools/tools_screen.dart`, `test/screens/render_matrix_test.dart` (remove the Task 1 skips)

**Interfaces:**
- Consumes: `CyberPanel`, `HazardBanner`, `AppTheme.mono`, `pumpScreen`, `kScreenMatrix`.

- [ ] **Step 1: Un-skip** the Tools matrix entries; run them and confirm they fail with the Task 1 overflow (this is the red step).
- [ ] **Step 2: Fix and restyle** both tabs following the review loop protocol: timer digits in the mono face, phase label and ring in amber/secondary/ok, pickers and stretch list inside `CyberPanel`s, long stretch names ellipsize or wrap instead of overflowing.
- [ ] **Step 3: Run the matrix and the full suite.** Expected: every Tools entry passes at all five sizes; PNGs reviewed per protocol.
- [ ] **Step 4: Commit** (`fix: tools page layout, hazard amber restyle`).

### Task 4: Home, Generate and Review restyle

**Files:**
- Modify: `lib/screens/home/home_screen.dart`, `lib/screens/generate/generate_screen.dart`, `lib/screens/generate/review_workout_screen.dart`, `lib/widgets/routine_card.dart`, `lib/widgets/exercise_tile.dart`, `lib/widgets/equipment_picker.dart`, `test/screens/render_matrix_test.dart`

- [ ] **Step 1: Add matrix tests** for Home (with a completed session and a saved routine, and with an empty database), Generate, and Review (reached with a generated draft, as `generate_screen_test.dart` does) across `kScreenMatrix`, each also writing a 400x800 PNG.
- [ ] **Step 2: Run; fix and restyle per the review loop protocol.** Keep the existing flows (generate, swap, remove, regenerate, save, start) untouched in behavior.
- [ ] **Step 3: Run `flutter test` and `flutter analyze`.** Expected: all pass.
- [ ] **Step 4: Commit** (`feat: restyle home, generate and review screens`).

### Task 5: Workout, Rest and Summary restyle

**Files:**
- Modify: `lib/screens/workout/active_workout_screen.dart`, `lib/widgets/rest_view.dart`, `lib/widgets/rep_stepper.dart`, `lib/widgets/set_dots.dart`, `lib/widgets/segment_bar.dart`, `lib/screens/workout/session_summary_screen.dart`, `test/screens/render_matrix_test.dart`

- [ ] **Step 1: Add matrix tests** for the active workout (a set in progress and a hold exercise), the rest view, and the summary, set up the way the existing `active_workout_screen_test.dart` and `session_summary_screen_test.dart` do.
- [ ] **Step 2: Run; fix and restyle per the review loop protocol.** Behavior unchanged: set logging, rest, back-button save, finish.
- [ ] **Step 3: Run `flutter test` and `flutter analyze`.** Expected: all pass.
- [ ] **Step 4: Commit** (`feat: restyle workout, rest and summary screens`).

### Task 6: History, Onboarding, Profile restyle and stray-color guard

**Files:**
- Modify: `lib/screens/history/history_screen.dart`, `lib/screens/onboarding/onboarding_screen.dart`, `lib/widgets/difficulty_badge.dart`, any remaining file the guard test flags
- Create: `test/theme/no_stray_colors_test.dart`
- Modify: `test/screens/render_matrix_test.dart`

- [ ] **Step 1: Write the guard test.** `no_stray_colors_test.dart` scans every `.dart` file under `lib/` except `lib/theme/app_theme.dart` and `lib/widgets/body_map.dart`, and fails listing file and line for any `Color(0x`, `Colors.` other than `Colors.transparent`, or `Colors.white`/`Colors.black` use.
- [ ] **Step 2: Run; expect it to list offenders.** Fix them by using theme roles or `AppPalette`.
- [ ] **Step 3: Add matrix tests** for History (with sessions and empty), Onboarding, and Onboarding editing; restyle per the review loop protocol.
- [ ] **Step 4: Run `flutter test` and `flutter analyze`.** Expected: all pass, guard test green.
- [ ] **Step 5: Commit** (`feat: restyle history and onboarding, add stray color guard`).

### Task 7: Exercise to stat mapping

**Files:**
- Create: `lib/domain/stat_mapping.dart`, `test/domain/stat_mapping_test.dart`

**Interfaces:**
- Produces: `enum StatKind { push, pull, legs, core, stam, flex }`; `Map<StatKind, double> statWeights(ExercisesTableData e)` returning weights that sum to 1.0, or an empty map when nothing maps.

- [ ] **Step 1: Write failing tests** in `stat_mapping_test.dart` (build `ExercisesTableData` values directly): role `cardio` -> `{stam: 1}` regardless of tags; role `mobility` with tags `chest,back` -> `{flex: 1}`; role `core` -> `{core: 1}`; strength `chest,triceps,shoulders` -> `{push: 1}`; strength `quads,glutes` + `back` -> push-free split `{legs: 2/3, pull: 1/3}`; `full body` -> push, pull, legs at 1/3; `lower back` -> core; unmapped tags like `chest to the floor and press up` -> `{}`; weights always sum to 1.0 or the map is empty. Add `every seeded exercise maps to at least one stat` using `seedExercises` on an in-memory db and `getAllExercises()`, listing unmapped names on failure.
- [ ] **Step 2: Run; expect failures** (file missing).
- [ ] **Step 3: Implement `statWeights`** in `stat_mapping.dart`; reuse the tag-splitting approach in `movement_pattern.dart` (lowercase, trim) but map every tag, not only the first.
- [ ] **Step 4: Run.** If the seed test lists exercises whose tags are instruction-text leaks, fix those seed rows in `lib/data/seed/exercises/*.dart` to real muscle tags; if only custom-style tags remain unmapped, extend the mapping instead. Expected after: all pass.
- [ ] **Step 5: Commit** (`feat: map exercises to stats`).

### Task 8: Stat engine

**Files:**
- Create: `lib/domain/stat_engine.dart`, `test/domain/stat_engine_test.dart`

**Interfaces:**
- Consumes: `StatKind`, `statWeights`.
- Produces:
  - `class SetRecord { const SetRecord({required ExercisesTableData exercise, required DateTime at, int? reps, double? weightKg, int? holdSec}); }`
  - `double setValue(SetRecord s)`
  - `const double kWeakThreshold = 35;` `const double kHalfLifeDays = 14;` `const Map<StatKind, double> kStatScale` (per-stat K; values are tunable, start with a typical week of that stat's own work giving about 50)
  - `Map<StatKind, double> computeStats(List<SetRecord> sets, {required DateTime now})` (all six keys always present, each in 0..100)
  - `List<StatKind> weakStats(Map<StatKind, double> stats)` (below threshold, weakest first)
  - `Map<StatKind, double> weaknessOf(Map<StatKind, double> stats)` (`(threshold - v) / threshold` clamped 0..1)
  - `({int level, double xp}) operatorLevel(Map<StatKind, double> stats, int sessionCount)` (level at least 1, `xp` in 0..1 exclusive of 1)

- [ ] **Step 1: Write failing tests:** `setValue` for 10 reps at 20 kg is 20, bodyweight 10 reps is 10, a 30 s hold is 10, null reps/weight/hold is 0 (not NaN); empty list gives all six stats exactly 0 and `weakStats` returns all six; more volume raises the stat and never exceeds 100; a set 14 days old counts half as much as one from `now`; a set dated after `now` counts the same as one at `now`; two histories scoring 80 and 40 for the same stat both lose points after a 14-day gap and the 80 loses more points than the 40; stats from a push-only history leave PULL at 0; `operatorLevel` is at least 1, never decreases when any stat rises, and `xp` stays below 1.
- [ ] **Step 2: Run; expect failures.**
- [ ] **Step 3: Implement** to the signatures: score per stat = sum of `setValue x weight x 0.5^(ageDays / kHalfLifeDays)` with `ageDays` clamped to at least 0; stat = `100 x (1 - e^(-score / K))`. Calibrate `kStatScale` so that, using a typical beginner week from the seed (three strength sessions of the generator's default prescription), PUSH, PULL and LEGS land within 40-60; record the calibration in a comment.
- [ ] **Step 4: Run the tests and `flutter analyze`.** Expected: all pass.
- [ ] **Step 5: Commit** (`feat: stat engine with decay`).

### Task 9: History query, provider, invalidation

**Files:**
- Modify: `lib/data/daos/session_dao.dart`, `lib/screens/workout/active_workout_screen.dart` (the two sites at the `completeSession` and `finishEarly` calls, next to the existing `ref.invalidate(weekActivityProvider)`), `test/data/session_dao_test.dart`
- Create: `lib/providers/stats_provider.dart`, `test/providers/stats_provider_test.dart`

**Interfaces:**
- Consumes: `SetRecord`, `computeStats`, `weakStats`, `operatorLevel`.
- Produces: `Future<List<SetRecord>> SessionDao.completedSetsSince(DateTime since)` (inner join of `session_sets`, `workout_sessions` and `exercises`; only `completed` sets of sessions with non-null `completedAt`; `at` is `completedAt`); `class StatsSnapshot { Map<StatKind, double> stats; List<StatKind> weak; int level; double xp; int sessionCount; bool hasHistory; }`; `final statsProvider = FutureProvider<StatsSnapshot>` (looks back 90 days, `now` from `DateTime.now()`).

- [ ] **Step 1: Write failing tests.** DAO: a completed session's completed sets are returned with the session's `completedAt`; a session with null `completedAt` returns nothing; an early-finished empty session (deleted) returns nothing; sets older than `since` are excluded. Provider: with an empty db `hasHistory` is false and all stats 0; after logging and completing a push session, `stats[push] > 0` and `hasHistory` is true; invalidation after completion refreshes it.
- [ ] **Step 2: Run; expect failures.**
- [ ] **Step 3: Implement** the DAO query, the provider, and add `ref.invalidate(statsProvider)` beside both existing invalidation sites in `active_workout_screen.dart`.
- [ ] **Step 4: Run `flutter test` and `flutter analyze`.** Expected: all pass.
- [ ] **Step 5: Commit** (`feat: stats provider from logged sets`).

### Task 10: Generator weakness bonus

**Files:**
- Modify: `lib/domain/session_generator.dart`, `lib/screens/generate/generate_screen.dart` (call at line ~110), `lib/screens/generate/review_workout_screen.dart` (call at line ~66), `test/domain/session_balance_test.dart`

**Interfaces:**
- Consumes: `weaknessOf`, `statWeights`, `statsProvider`.
- Produces: `fillFormula` gains an optional `Map<StatKind, double>? weakness`; each candidate's score gains `1.5 x sum(weight x weakness[stat])` (below the pattern bonus of 4); `null` or empty means no bonus, so existing behavior is unchanged.

- [ ] **Step 1: Write failing tests:** with `weakness = {pull: 1.0}` over 50 seeded runs, the share of strength slots filled by PULL exercises is higher than with `weakness: null` on the same seeds; the existing balance and variety tests still pass with a weakness map set; with all-zero stats (all weaknesses 1.0) results are statistically unchanged from `null` (same distinct-exercise count within 10%).
- [ ] **Step 2: Run; expect failures.**
- [ ] **Step 3: Implement** the optional parameter and bonus; in both screens read `statsProvider` (use `.valueOrNull`/`maybeWhen` so loading or error means no bias) and pass `weaknessOf(snapshot.stats)` only when `hasHistory`.
- [ ] **Step 4: Run `flutter test` and `flutter analyze`.** Expected: all pass.
- [ ] **Step 5: Commit** (`feat: bias generator toward weak stats`).

### Task 11: Body map, Stats screen, tab, Home alert

**Files:**
- Create: `lib/widgets/body_map.dart`, `lib/screens/stats/stats_screen.dart`, `test/widgets/body_map_test.dart`, `test/screens/stats_screen_test.dart`
- Modify: `lib/router.dart` (fourth tab `/stats`, nav index and paths), `lib/screens/home/home_screen.dart`, `test/router_redirect_test.dart` if it asserts the tab count, `test/screens/render_matrix_test.dart`

**Interfaces:**
- Consumes: `statsProvider`, `StatsSnapshot`, `StatKind`, `CyberPanel`, `HazardBanner`.
- Produces: `BodyMap({required Map<StatKind, double> stats, required void Function(StatKind) onRegionTap})` (CustomPaint, front view, regions shaded by stat opacity `0.14 + 0.78 x value / 100`, weak regions outlined in the warning color; PUSH = chest and shoulders, PULL = lat strips, LEGS, CORE, STAM = heart, FLEX = hip ring; shapes hand-ported from the mockup's `figure()` SVG paths, no new package); `StatsScreen` at route `/stats`.

- [ ] **Step 1: Write failing tests.** `body_map_test.dart`: tapping inside the chest region calls `onRegionTap(StatKind.push)`, inside the hip ring calls `StatKind.flex`; tapping outside all regions calls nothing. `stats_screen_test.dart`: with a pull-weak history the screen shows six stat labels, the rounded pull value (for example `31`), and an imbalance banner naming PULL; with empty history it shows a "no data yet, finish a session" state and no banner, no NaN text; tapping a region shows what trains it (a bottom sheet naming example exercises of that stat from the seed). Router: navigating to `/stats` selects the fourth nav destination. Home: shows the one-line imbalance alert only when `hasHistory` and at least one stat is weak, tapping it goes to `/stats`.
- [ ] **Step 2: Run; expect failures.**
- [ ] **Step 3: Implement** the widgets, screen (body map left, stat bars right, level and XP bar, imbalance banner, session count), route and fourth tab (`Icons.bolt`), and the Home alert.
- [ ] **Step 4: Add matrix tests** for Stats with a mixed history, and with empty history, over `kScreenMatrix`, then run the review loop protocol on the Stats screen and Home alert.
- [ ] **Step 5: Run `flutter test` and `flutter analyze`.** Expected: all pass.
- [ ] **Step 6: Commit** (`feat: stats screen, body map, home imbalance alert`).

### Task 12: Final verification and wrap-up

**Files:**
- Modify: Projects Vault `projects/mobile-apps/workout-app/tasks.md` and `decisions.md`

- [ ] **Step 1: Full run.** `flutter test` (all green, count above 202) and `flutter analyze` (clean). Run `graphify update .` as the project rules require.
- [ ] **Step 2: Build.** `flutter build apk --release --split-per-abi`; report the APK path and size.
- [ ] **Step 3: Whole-branch review.** Dispatch one fresh reviewer on the most capable model over the branch diff; fix real findings.
- [ ] **Step 4: Update the vault.** Append a dated entry to `decisions.md` (calibration constants chosen, any seed rows fixed, the reproduced Tools bug and its fix), check off tasks in `tasks.md`, commit and push the vault. Do not push the app repo.
- [ ] **Step 5: Hand back** with the APK path and the list of anything left unresolved by the review loop (rounds that hit the cap).
