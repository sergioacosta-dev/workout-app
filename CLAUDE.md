# workout_app — Project Rules

Flutter workout tracker. Riverpod + Drift (SQLite). v1 complete, installed and tested on a real phone.

---

## Setup

```bash
fvm flutter pub get
fvm flutter pub run build_runner build --delete-conflicting-outputs   # Drift + Riverpod codegen
fvm flutter run
```

SDK pinned via `fvm` (`.fvm/fvm_config.json` → `stable`). Re-run `build_runner` after changing anything under `lib/data/tables/` (Drift schema) or a `@riverpod`-annotated provider — generated code silently goes stale otherwise.

## Backups and the database version

A backup file only restores into the same `schemaVersion` (`lib/data/backup.dart`). Before bumping it, teach `parseBackup` to read the older files, or every backup people saved stops working.

## Known Gotcha: `ref.invalidate()` on async providers

`ref.invalidate()` starts a refetch — it does **not** synchronously remove the old value. The widget tree keeps rendering stale data until the refetch resolves. This caused a real dashboard-staleness bug and a `Dismissible`-widget race (item still "in the tree" after its own dismiss animation because the list hadn't actually updated yet).

**When building list UI backed by an invalidate-driven async provider:** use synchronous local optimistic state (a hidden-ids set) rather than relying on invalidate-then-refetch to remove an item immediately. Invalidate every derived/composite provider at each mutation site, not just the obviously-affected one.

## Structure

```
lib/
├── data/
│   ├── tables/     # Drift schema
│   ├── daos/       # CRUD per table
│   └── seed/       # preset exercises: per-role lists in seed/exercises/, idempotent upsert-by-name on every launch
├── domain/         # pure Dart: session_formula, session_generator, equipment_eligibility, profile_equipment
├── providers/      # Riverpod providers
├── screens/        # home, generate (formula editor + review), workout, history, tools, onboarding
└── theme/
```

## Adding exercises

Append to the matching list under `lib/data/seed/exercises/` (role = warmup|cardio|strength|core|mobility, tier = beginner|intermediate|advanced). `seedExercises` upserts by name on every launch, so existing installs get new presets; never rely on a fresh database. `test/data/exercise_library_test.dart` enforces per-equipment coverage.

## Testing

Provider-level logic has unit tests. No widget/UI test suite yet — verify UI changes by actually running the app.

---

## 7 Deadly Sins of Vibecoding

Verify all 7 before marking any task complete.

### 1. Safe Defaults
**Never ship permissive configs.** Production code must be locked down from the start.
- ❌ `CORS: *`, `DEBUG=True`, open firewall rules, world-readable file permissions, default admin credentials
- ✅ Allowlist specific origins, disable debug in prod, least-privilege on all configs and file permissions

### 2. Logging & Monitoring
**Silent code is blind code.** Every meaningful action and failure must leave a trace.
- ❌ Empty `except`/`catch` blocks, no request logging, swallowed errors, no alerting on failures
- ✅ Structured logs with severity levels, trace IDs on requests, log errors with context — never log secrets or PII

### 3. Dependency Hygiene
**Every package is a liability.** Vet before you install; pin what you keep.
- ❌ Unpinned versions (`requests`, `^1.0.0`), abandoned packages, unaudited installs, unnecessary dependencies
- ✅ Pin exact versions, run `pip audit` / `npm audit`, remove unused deps, prefer stdlib over micro-packages

### 4. Secrets
**A secret in code is already leaked.** Zero tolerance.
- ❌ Hardcoded API keys, passwords in source, `.env` committed to git, secrets appearing in logs or error messages
- ✅ Environment variables or a secrets manager, `.env` in `.gitignore`, startup validation that required secrets exist

### 5. Input Handling
**Never trust the caller.** Validate and sanitize at every system boundary.
- ❌ Raw user input passed to queries/shell/file paths, trusting client-side validation alone, no length limits
- ✅ Schema validation on entry, parameterized queries, path canonicalization, reject-early with clear error messages

### 6. Authentication
**Prove identity before anything else.** Use proven libraries — never roll your own.
- ❌ Unprotected endpoints, custom session token logic, plain-text password storage, no token expiry
- ✅ Established auth libraries (OAuth 2.0, JWT with short TTLs), bcrypt/argon2 for passwords, re-auth on sensitive actions

### 7. Authorization
**Authentication ≠ Authorization.** Verify permissions at every layer, default to deny.
- ❌ Checking auth but not ownership (IDOR), admin logic gated only on the frontend, assuming logged-in = permitted
- ✅ Server-side permission checks on every action, resource ownership validated, least-privilege roles, deny by default

---

### Pre-Completion Checklist

Before marking any task done:
- [ ] **Safe defaults** — no permissive configs shipped
- [ ] **Logging** — errors and key actions are logged; no secrets in logs
- [ ] **Dependencies** — all new packages vetted, pinned, and necessary
- [ ] **Secrets** — zero hardcoded credentials; `.env` excluded from git
- [ ] **Input handling** — all external input validated at the boundary
- [ ] **Authentication** — all endpoints that need auth have it
- [ ] **Authorization** — permission checks happen server-side, deny by default

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- ALWAYS read graphify-out/GRAPH_REPORT.md before reading any source files, running grep/glob searches, or answering codebase questions. The graph is your primary map of the codebase.
- IF graphify-out/wiki/index.md EXISTS, navigate it instead of reading raw files
- For cross-module "how does X relate to Y" questions, prefer `graphify query "<question>"`, `graphify path "<A>" "<B>"`, or `graphify explain "<concept>"` over grep — these traverse the graph's EXTRACTED + INFERRED edges instead of scanning files
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).
