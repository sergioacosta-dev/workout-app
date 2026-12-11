# Workout Plans Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans. Steps use checkbox (`- [ ]`) syntax.

**Goal:** Six ready-made plans the user follows day by day, each day generated from their equipment and level.

**Architecture:** Plans are Dart constants; progress is derived from completed sessions of routines tagged with a plan run and day. Starting a day reuses the generator and the Review screen.

**Tech Stack:** Flutter, Riverpod 3, Drift (schema v5 -> v6), go_router.

**Spec:** Projects Vault `projects/mobile-apps/workout-app/plan.md`, "Workout plans (design, 2026-12-10)".

## Global Constraints
- Base branch `feat/workout-types`. Flutter at `~/fvm/versions/stable/bin/flutter`.
- Every workout day fills completely for a beginner with no equipment.
- Plan workouts never appear in Saved routines (`source: 'plan'`).
- Quitting a plan never deletes routines or sessions.
- New routes are opened with `context.push` (iPhone has no system back).
- Migration stays inside the existing `onUpgrade` transaction.

## Review Focus
1. A rest day must cover a whole calendar day, including across a month end.
2. A workout quit with zero sets must not tick the day; reusing that saved day must work.
3. Starting a second plan ends the first; old progress must not leak into a restart.
4. A stored plan key that no longer exists shows no active plan instead of crashing.
5. Finishing a workout must refresh the Home card without an app restart.

## Task 1: Plan definitions and progress rules
**Files:** Create `lib/domain/plans.dart`, `test/domain/plans_test.dart`.

**Produces:**
- `class PlanStep { final WorkoutType? type; final String? time; bool get isRest; }`
- `class WorkoutPlan { final String key, name, blurb; final List<PlanStep> steps; }`
- `const/final List<WorkoutPlan> kPlans`; `WorkoutPlan? planByKey(String key)`
- `({Set<int> done, int? next}) planProgress(WorkoutPlan plan, Map<int, DateTime> finished, {required DateTime startedAt, required DateTime now})` - indices into `steps`; `next` is null when no workout day remains.

Keys and lengths: `challenge30` 30, `fat_burn` 28, `muscle_build` 42, `kickstart` 14, `endurance` 28, `flexibility` 14. Weekly patterns and times are the spec's table.

Rest rule: a rest step is done when `today >= date(previous step) + 2 days`; its own date is `date(previous) + 1`. The step before day 1 is the run's start.

- [ ] Failing tests: keys/lengths; first step of every plan is a workout; times are in `{'15 min','30 min','45 min'}`; every workout step fills with no equipment at beginner; next is 0 on a new run; missed days wait; rest after Monday's workout is still next on Tuesday and done on Wednesday; two rests in a row; month end; all workouts done gives `next == null`.
- [ ] Implement; tests pass; commit.

## Task 2: Database v6
**Files:** Create `lib/data/tables/plan_runs_table.dart`, `lib/data/daos/plan_dao.dart`, `test/data/plan_dao_test.dart`, `test/data/migration_v6_test.dart`. Modify `routines_table.dart`, `routine_dao.dart`, `database.dart`, `test/support/old_schema.dart`.

**Produces:**
- Table `plan_runs`: `id`, `planKey`, `startedAt` (default now), `endedAt` nullable.
- `routines.planRunId`, `routines.planStep` (nullable ints); `createRoutine(..., int? planRunId, int? planStep)`.
- `PlanDao`: `Future<PlanRunsTableData?> activeRun()`, `Future<int> startRun(String planKey)` (ends any active run), `Future<void> endRun(int id)`, `Future<Map<int, DateTime>> finishedSteps(int runId)`, `Future<RoutinesTableData?> routineForStep(int runId, int step)`.
- `downgradeToV5(db)` in `old_schema.dart`; `downgradeToV4` calls it first.

- [ ] Failing tests: start/end; second start ends the first; finished steps only count completed sessions of that run; `finishEarly` with zero sets does not count; ending a run keeps sessions; v5 -> v6 keeps routines and sessions and opens with no active run.
- [ ] Implement, run `build_runner`, tests pass; commit.

## Task 3: Starting a day and saving it
**Files:** Create `lib/providers/plan_providers.dart`, `lib/screens/plans/start_plan_day.dart`. Modify `session_generator.dart`, `review_workout_screen.dart`.

**Produces:**
- `typedef PlanDayRef = ({int runId, int step, String name});` and `GenerateDraft.planDay` (nullable).
- `activePlanProvider`: `FutureProvider<({PlanRunsTableData run, WorkoutPlan plan, Set<int> done, int? next})?>`; watches `lastWorkoutProvider` so finishing a workout refreshes it.
- `Future<void> startPlanDay(BuildContext, WidgetRef, WorkoutPlan, PlanRunsTableData run, int step)` - pushes `/workout/:id` if the day already has a routine, else pushes Review with a draft.
- Review with `planDay`: no name prompt; routine name `'<Plan> · Day <n>'`, `source: 'plan'`.

- [ ] Failing widget test: saving a plan draft stores run, step, name, source, with no dialog.
- [ ] Implement; tests pass; commit.

## Task 4: Screens
**Files:** Create `lib/screens/plans/plans_screen.dart`, `plan_detail_screen.dart`, `plan_home_card.dart`, `test/screens/plans_screen_test.dart`. Modify `router.dart`, `home_screen.dart`, `render_matrix_test.dart`, `README.md`.

- Routes `/plans`, `/plans/:key`.
- Home card: no plan -> "Plans"; active -> "Up next" with Start; rest -> "Rest day"; finished -> "Plan complete".
- Detail: day list with ticks; "Start plan" (asks before replacing another) or "Start Day N"; menu Restart / Quit plan, both confirmed.

- [ ] Failing widget tests: list shows six plans; Start plan makes it active; Quit confirms and ends it; Home card states; unknown stored key shows the "Plans" card.
- [ ] Implement; add both screens to `render_matrix`; full suite and analyze; commit.
