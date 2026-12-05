# Pomodoro App — Phase 1 Tasks

Sequential plan. One task at a time: implement, verify, tick the box, commit.

Legend: `[ ]` pending · `[x]` done and verified

---

## Task 1 — Project setup and structure
- [x] Create the project skeleton: `package.json`, `bin/`, `src/`, `src/core/`, `src/ui/`, `tests/`.
- [x] Add `src/config.js` as the single source of truth for durations, paths and env overrides.
- [x] Add `src/main.js` CLI entry with `--help` / `--version` and a command registry stub.
- [x] Add `.gitignore`, `README.md` (initial), `git init`.
- **Verify:** `node src/main.js --version` and `--help` work; `npm test` passes; config defaults + env override load correctly.
- **Done:** 12/12 tests pass; `pomo config` reflects `POMODORO_FOCUS_MINUTES=50`; unknown command exits 2.

## Task 2 — Data storage layer
- [ ] `src/core/storage.js`: open SQLite DB (built-in `node:sqlite`) at the configured path, create parent dir.
- [ ] Schema v1: `tasks`, `sessions`, `meta` tables + indexes; idempotent migration runner (`meta.schema_version`).
- [ ] `openDatabase()` / `close()` helpers; WAL mode; foreign keys on.
- **Verify:** temp-dir test — DB created, schema version = 1, re-open is idempotent.

## Task 3 — Timer engine
- [ ] `src/core/timer.js`: pure state machine — `idle → running ⇄ paused → finished`.
- [ ] Phases: focus / short break / long break; long break after N focus sessions.
- [ ] Actions: start, pause, resume, reset, skip; `tick(now)` returns remaining ms and transition events.
- [ ] Injectable clock (no `Date.now()` inside logic); no I/O in this module.
- **Verify:** unit tests for transitions, pause/resume arithmetic, auto long-break after 4 focus sessions, skip.

## Task 4 — Task management service
- [ ] `src/core/tasks.js`: add, list, get, edit, complete, delete; validation (non-empty title).
- [ ] `incrementPomodoros(taskId)` counter used by completed focus sessions.
- **Verify:** CRUD round-trip test on a temp DB; deleting a task leaves sessions intact (task_id set NULL).

## Task 5 — Activity log and statistics
- [ ] `src/core/log.js`: record completed session (type, planned/actual duration, start/end, task id).
- [ ] `history({from,to,limit})`, `dailyStats(date)` → focus count, total focus minutes, break minutes.
- **Verify:** insert sessions across two days, assert per-day aggregates and ordering.

## Task 6 — Notifications
- [ ] `src/core/notify.js`: terminal bell (BEL) always; use `termux-notification` when present; silent no-op otherwise.
- [ ] Title/body per phase end; never throw if the binary is missing.
- **Verify:** unit test with injected `spawn` stub — bell emitted, missing binary handled.

## Task 7 — CLI: timer commands
- [ ] `start [--task <id>] [--minutes N]`, `pause`, `resume`, `reset`, `skip`, `status`.
- [ ] Live countdown loop in `src/ui/cli.js` (1 s tick), reads state file so commands work across invocations.
- [ ] On phase end: record session, notify, advance phase.
- **Verify:** manual run with `--minutes 1` (and a 5 s smoke script), state persists between commands.

## Task 8 — CLI: task commands
- [ ] `task add <title>`, `task list [--all]`, `task edit <id> --title`, `task done <id>`, `task rm <id>`.
- [ ] Aligned table output; pomodoro count per task.
- **Verify:** manual round-trip of every subcommand.

## Task 9 — CLI: log and stats commands
- [ ] `log [--days N] [--limit N]`, `stats [--date YYYY-MM-DD]`, `today` alias.
- **Verify:** seeded data renders correct table and totals.

## Task 10 — Test suite pass
- [ ] `npm test` runs all unit tests via `node --test`; add integration test for the CLI dispatcher.
- **Verify:** full green run, no network, no leftover temp files.

## Task 11 — Documentation
- [ ] Finalize `README.md`: stack justification, install, usage examples, config table, project structure, Termux notes.
- **Verify:** every documented command actually runs as written.

## Task 12 — GitHub Actions build & release
- [ ] `.github/workflows/ci.yml`: test on push/PR (Node 22 + 24).
- [ ] `.github/workflows/release.yml`: on `v*` tag — test, build tarball artifact, create GitHub Release with notes + attached `.tar.gz`.
- **Verify:** `actionlint`-style review + YAML parse check locally; document tagging flow in README.

## Task 13 — Git history and first tag
- [ ] Clean commit history, `.gitignore` verified, tag `v0.1.0` after the release workflow is in place.
- **Verify:** `git log --oneline` is readable; `git status` clean.
