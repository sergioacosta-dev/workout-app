# Workout App — Design Spec
**Date:** 2026-08-12  
**Stack:** Flutter (Android + iOS + Web) · SQLite (local-first) · No backend for v1

---

## Overview

A cross-platform workout app for any fitness level and any equipment. V1 is fully local — no accounts, no cloud, no cost to scale. Cloud sync and premium features are explicitly deferred to a future version.

---

## Core Features

### 1. Onboarding (first launch only)
Six questions to build a user profile stored locally:
- **Goal** — Build muscle / Lose weight / Improve endurance / Stay active / Reduce stress / Improve flexibility
- **Why** — General health / Sport performance / Aesthetic / Rehabilitation / Mental wellness / Event prep
- **Fitness level** — Beginner / Intermediate / Advanced
- **Equipment** — None (bodyweight) / Dumbbells / Resistance bands / Full gym / Yoga mat
- **Preferred style** — Weightlifting / Cardio / HIIT / Yoga / Stretching / Mixed
- **Time per session** — 15 min / 30 min / 45 min / 60 min+

The "why" answer drives personalization alongside goal — e.g. mental wellness + stay active surfaces yoga/stretching over HIIT even if fitness level and equipment are the same.

Profile saved to SQLite. Skippable — defaults to Beginner / No equipment / 30 min / Mixed.

---

### 2. Workout Library (preset routines)
Curated routines tagged by goal, why, equipment, fitness level, style, and duration. On the home screen, routines are filtered to match the user profile by default — filter can be adjusted manually.

Routine styles include: Weightlifting, Cardio, HIIT, Yoga, Stretching, Mobility, Mixed.

Each routine contains:
- Name, description, difficulty badge, style tag
- Required equipment tags
- Ordered list of exercises (name, sets, reps or hold duration, rest time, instructions, optional demo image)
- Estimated total duration

Yoga poses and stretching movements use **hold duration** (seconds) instead of reps. Rest between poses is optional and configurable.

Users can **duplicate any preset** to create a personal copy they can edit freely. Originals are read-only.

---

### 3. Manual Routine Builder
Create a routine from scratch:
- Name the routine
- Add exercises from a searchable exercise library (bundled, ~150–200 exercises)
- Set sets, reps/duration, and rest time per exercise
- Reorder exercises via drag-and-drop
- Save to "My Routines"

All custom routines are fully editable and deletable.

---

### 4. Workout Logging
When a user starts any routine (preset or custom):
- Each exercise is shown one at a time
- User logs actual sets/reps/weight (or marks as done for bodyweight)
- Rest timer fires automatically between sets (using the routine's configured rest time)
- Session summary shown at the end: total time, exercises completed, personal records flagged

Log entries saved to SQLite with timestamp. History screen shows past sessions.

---

### 5. Tools (Timer tab)
Standalone tools accessible from the bottom nav — not tied to a routine:

**Drill / Rest Timer**
- Set work interval and rest interval
- Set number of rounds
- Large display, audio cues, vibration
- Runs in the foreground with a persistent notification so it survives screen-off

**Stretch / Mobility Timer**
- Add a sequence of stretches with individual hold durations (e.g. hamstring 30s, hip flexor 45s)
- Audio and vibration cue to switch sides or move to next stretch
- Optional rest interval between stretches
- Save sequences for reuse

---

## Data Model (SQLite via `sqflite`)

```
user_profile        — goal, why, level, equipment, style_pref, time_pref, created_at
exercises           — id, name, muscle_groups, equipment, style, instructions, image_path, is_hold (bool)
routines            — id, name, description, source (preset|custom), style, tags, created_at
routine_exercises   — routine_id, exercise_id, sets, reps, duration_sec, rest_sec, sort_order
workout_sessions    — id, routine_id, started_at, completed_at
session_sets        — session_id, exercise_id, set_number, reps, weight_kg, hold_sec, completed
stretch_sequences   — id, name, created_at
stretch_sequence_items — sequence_id, name, hold_sec, sort_order
```

---

## Navigation

Bottom nav with 4 tabs:
1. **Home** — filtered routine recommendations + "My Routines"
2. **Library** — full browse/search of all preset routines and exercise library (including yoga/stretching)
3. **Tools** — drill/rest timer + stretch/mobility timer with saved sequences
4. **History** — past workout sessions with summary stats

---

## Tech Stack

| Concern | Choice | Reason |
|---------|--------|--------|
| Framework | Flutter (fvm) | Already installed; single codebase for Android, iOS, web |
| Local DB | sqflite + drift | Type-safe SQLite ORM for Flutter |
| State management | Riverpod | Lightweight, testable, no boilerplate |
| Navigation | go_router | Declarative, deep-link ready for future |
| Timer | flutter_foreground_task | Survives screen-off on Android |
| UI | Material 3 | Cross-platform, well-supported in Flutter |

---

## Out of Scope (v1)

- User accounts / cloud sync
- AI routine generation
- Social features
- Apple Watch / Wear OS
- Video demos (static images or text only)
- In-app purchases

---

## Project Path

`~/Projects/active/workout-app/` on Omarchy
