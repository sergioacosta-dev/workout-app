# workout_app

**Try it in the browser: https://workout-app-web-nu.vercel.app**

Flutter workout app that builds each session from your equipment, level and time, then runs it with set logging and rest timers. Everything stays on your device: no account, no backend. Runs on Android and the web.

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

- Seven ready-made plans (30-Day Challenge, Fat Burn, Muscle Build, Beginner Kickstart, Endurance Builder, Flexibility Reset, Warrior Monk); each day is generated from your equipment and level, and missed days wait for you
- Smart session generator: your profile (goal, level, time, equipment) suggests a formula of role blocks (warm-up, cardio, strength, core, mobility); adjust it freely, then fill it into a mixed session with swap/remove before saving
- Saved routines (swipe-to-delete)
- Active workout session: per-set logging, rest timer, drill timer
- Exercise library with coaching and practice
- Session history with duration and routine name, plus stats panels
- Three themes; backup and restore to a file
- Local-only persistence — no backend, no account system

## Known Gaps

- `ref.invalidate()` on async providers doesn't synchronously remove stale UI state — see the `ref.invalidate()` lesson in project memory before touching list-invalidation logic.
- iOS builds for the simulator but has not run on a real device.
