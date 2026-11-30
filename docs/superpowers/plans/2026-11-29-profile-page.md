# Profile Page Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The Home profile button opens a page that shows and edits the training answers and workout locations.

**Architecture:** A new `ProfileScreen` watches `userProfileProvider`; each answer row opens a bottom sheet and writes one column. The Places list becomes a `PlacesList` widget shared by `/places` and the profile page. The onboarding questions move to one enum used by both, and onboarding's edit mode is deleted.

**Tech Stack:** Flutter, Riverpod, Drift, go_router. No new packages.

**Spec:** `/mnt/d/AI_setup/vaults/Projects_Vault/projects/mobile-apps/workout-app/plan.md`, section "Profile page (2026-11-29)".

## Global Constraints

- Branch `feat/profile-page`. Flutter is `~/fvm/versions/stable/bin/flutter` (called `flutter` below).
- No database schema change, no new packages. No "active location" picker.
- First-run onboarding looks and behaves the same.
- Copy: AppBar `Profile`; section labels `YOUR TRAINING`, `WORKOUT LOCATIONS`; row labels `Goal`, `Why`, `Level`, `Style`, `Session`; failures `Could not save. Please try again.`
- Run `/verify` before each commit. End commit messages with the session attribution lines.

## Review Focus

1. 320x568 screen at text scale 2.0: the page and a six-option sheet scroll with no overflow, and the last option is tappable (Task 2).
2. Save fails: the snackbar shows and the row keeps the old answer (Task 2).
3. Two quick changes to different answers: both persist (Task 1).
4. Double-tap on a sheet option: one save, and the profile page stays open (Task 2).
5. Saved value not in the option list (older or blank data): the row and sheet still render, with nothing marked (Task 2).

---

### Task 1: Shared questions and single-answer save

**Files:**
- Create: `lib/domain/profile_questions.dart`
- Modify: `lib/data/daos/user_profile_dao.dart`, `lib/screens/onboarding/onboarding_screen.dart`
- Test: `test/data/user_profile_dao_test.dart`

**Interfaces:**
- Produces: `enum ProfileQuestion { goal, why, level, style, time }` with `final String label; final String text; final List<String> options;`. Labels are the row labels above; `text` and `options` are copied unchanged from `_questions` in onboarding, in the same order.
- Produces: `Future<void> UserProfileDao.updateAnswer(ProfileQuestion question, String value)`

- [ ] **Step 1: Write the failing tests** in the existing DAO test file, using its database setup. Save a profile with `goal: 'Stay active', why: 'General health', level: 'Beginner', equipment: 'legacy', stylePref: 'Mixed', timePref: '30 min'`.
  - `updateAnswer changes only that column`: `updateAnswer(ProfileQuestion.why, 'Aesthetic')`, then assert `why == 'Aesthetic'` and `goal`, `level`, `equipment`, `stylePref`, `timePref`, `id`, `createdAt` equal the values read before.
  - `updateAnswer maps every question to its column`: for each `q` in `ProfileQuestion.values`, write `'v-${q.name}'`; assert `goal == 'v-goal'`, `why == 'v-why'`, `level == 'v-level'`, `stylePref == 'v-style'`, `timePref == 'v-time'` (this also covers consecutive changes) and `equipment == 'legacy'`.

- [ ] **Step 2:** Run `flutter test test/data/user_profile_dao_test.dart`. Expected: FAIL, `ProfileQuestion` / `updateAnswer` undefined.

- [ ] **Step 3: Implement** the enum and `updateAnswer` (a Drift `update(userProfileTable).write(companion)` that sets one column; the table holds one row). Point onboarding's question list at `ProfileQuestion.values` and delete `_questions` and `_Question`.

- [ ] **Step 4:** Run `flutter test test/data/user_profile_dao_test.dart test/screens/places_screen_test.dart test/screens/render_matrix_test.dart`. Expected: PASS.

- [ ] **Step 5: Commit** `refactor: shared profile questions and single-answer save`

### Task 2: Profile page

**Files:**
- Create: `lib/screens/profile/profile_screen.dart`
- Modify: `lib/router.dart`, `lib/screens/places/places_screen.dart`, `lib/screens/onboarding/onboarding_screen.dart`
- Test: create `test/screens/profile_screen_test.dart`; modify `test/screens/places_screen_test.dart`, `test/screens/render_matrix_test.dart`, `test/screens/layout_smoke_test.dart`

**Interfaces:**
- Consumes: `ProfileQuestion`, `UserProfileDao.updateAnswer`.
- Produces: `class ProfileScreen extends ConsumerWidget` (route `/profile`); `class PlacesList extends ConsumerWidget` in `places_screen.dart`, a stretch `Column` holding the place panels and the Add place button, including its loading and error states.
- `OnboardingScreen` loses the `editing` parameter, edit-mode prefill, the `Edit profile` AppBar and `_profileEquipment`.

- [ ] **Step 1: Write the failing tests** in `profile_screen_test.dart`. Copy the in-memory database, router, `_tap`, `_end` pattern from `places_screen_test.dart`, but do not override `userProfileProvider`: save a real profile (values as in Task 1) and create place `Home`.
  - `shows the saved answers and locations`: finds `YOUR TRAINING`, the five labels and five saved values, `WORKOUT LOCATIONS`, `Home`, `Add place`.
  - `picking an option saves only that answer`: tap `General health` row, finds `Why are you working out?`, tap `Aesthetic`. Sheet is gone, row shows `Aesthetic`, database `why == 'Aesthetic'`, `equipment == 'legacy'`, `goal` unchanged.
  - `dismissing the sheet saves nothing`: open the Why sheet, `t.tapAt(const Offset(10, 10))`; sheet gone, `why` unchanged.
  - `the current answer is marked`: in the Why sheet, exactly one `Icons.check`, in the `General health` option.
  - `a value outside the options still shows`: saved `why: 'Old reason'`; row shows `Old reason`, sheet opens with no `Icons.check`.
  - `a failed save keeps the old answer`: run `db.customStatement("CREATE TRIGGER no_update BEFORE UPDATE ON user_profile BEGIN SELECT RAISE(ABORT, 'no'); END")`, pick `Aesthetic`; finds `Could not save. Please try again.` and `General health`.
  - `double tap on an option keeps the page open`: tap `Aesthetic` twice with no pump between (`warnIfMissed: false` on the second), settle; `ProfileScreen` still found, `why == 'Aesthetic'`.
  - `a location opens its editor`: tap `Home`; finds `PlaceEditorScreen`.
  - `small screen with large text scrolls`: 320x568, `TextScaler.linear(2.0)`; no exception; open the Goal sheet, `ensureVisible` and tap `Improve flexibility`; no exception, `goal == 'Improve flexibility'`.
  - `the app router sends /profile to the page`: pump `MaterialApp.router` with `ref.watch(routerProvider)`, call `go('/profile')`; finds `ProfileScreen`.

- [ ] **Step 2:** Run `flutter test test/screens/profile_screen_test.dart`. Expected: FAIL, `profile_screen.dart` missing.

- [ ] **Step 3: Implement.** Extract `PlacesList` (move `_add`, `_delete`, `_summary` with it); `PlacesScreen` becomes a `ListView` with padding 16 containing it. `ProfileScreen` is a `ListView`: label, one `CyberPanel` per `ProfileQuestion` (label, value, chevron; value wraps), label, `PlacesList`. Profile loading shows a spinner; error or null shows `Could not load your profile.` The sheet is `showModalBottomSheet<String>` with `isScrollControlled: true`, `useSafeArea: true`, a scrollable body with the question text and one `ListTile` per option, `trailing: Icon(Icons.check)` on the current one. It pops the chosen value; save with `updateAnswer` only when non-null and different. Catch failures, `debugPrint` them and show the snackbar. Route `/profile` to `ProfileScreen`.

- [ ] **Step 4: Remove edit mode and update old tests.**
  - `places_screen_test.dart`: delete `editing the profile has no equipment step` and the `/profile` route in `_pump`.
  - `render_matrix_test.dart`: replace `profile editing $tag` with `profile $tag` that pumps `const ProfileScreen()` with the same db, expects `YOUR TRAINING` and `Build muscle`, no exception, and keeps the `profile-$tag` screenshot.
  - `layout_smoke_test.dart`: replace the `onboarding editing` entry with `'profile': const ProfileScreen()`.

- [ ] **Step 5:** Run `flutter test` and `flutter analyze`. Expected: all pass; no new analyze notices over the 8 existing ones.

- [ ] **Step 6:** Look at `build/screens/profile-*.png` and check the layout against the mockup's option A.

- [ ] **Step 7: Commit** `feat: profile page with editable answers and locations`
