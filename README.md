# workout_app

Personal Flutter workout tracker — browse preset routines, build custom ones, run a timed workout session with set logging and rest timers, and review history. v1 complete; installed and running on a real phone since 2026-08-29 with zero crashes in a live debug session.

## Stack

- **Flutter** (SDK pinned via `fvm` — matches the `vehicle_maintenance` convention)
- **Riverpod** (`flutter_riverpod` + code-gen via `riverpod_generator`) for state management
- **Drift** (SQLite) for local persistence — routines, exercises, sessions, sets

## Getting Started

```bash
fvm flutter pub get
fvm flutter pub run build_runner build --delete-conflicting-outputs   # generates Drift + Riverpod code
fvm flutter run
```

Re-run `build_runner` after changing anything under `lib/data/tables/` (Drift schema) or a `@riverpod`-annotated provider.

## Structure

```
lib/
├── data/
│   ├── tables/     # Drift table definitions (schema)
│   ├── daos/       # data-access objects — CRUD per table
│   └── seed/       # preset exercises (per-role lists in seed/exercises/), upserted by name on every launch
├── domain/         # pure Dart: session formula, session generator, equipment eligibility
├── providers/      # Riverpod providers (state, DB access)
├── screens/
│   ├── home/       # saved routines, profile entry
│   ├── generate/   # formula editor + review (swap/remove/save)
│   ├── workout/    # active session — set logging, rest timer
│   ├── history/    # completed session log
│   ├── tools/      # drill/rest timer, stretch sequence timer
│   └── onboarding/ # profile questions incl. equipment (also used to edit the profile)
└── theme/
```

## Features

- Six ready-made plans (30-Day Challenge, Fat Burn, Muscle Build, Beginner Kickstart, Endurance Builder, Flexibility Reset); each day is generated from your equipment and level, and missed days wait for you
- Smart session generator: your profile (goal, level, time, equipment) suggests a formula of role blocks (warm-up, cardio, strength, core, mobility); adjust it freely, then fill it into a mixed session with swap/remove before saving
- Saved routines (swipe-to-delete)
- Active workout session: per-set logging, rest timer, drill timer
- Session history with duration and routine name
- Local-only persistence — no backend, no account system

## Known Gaps

- `ref.invalidate()` on async providers doesn't synchronously remove stale UI state — see the `ref.invalidate()` lesson in project memory before touching list-invalidation logic.
- No automated test suite for UI/widget layer (provider-level logic has unit tests).
