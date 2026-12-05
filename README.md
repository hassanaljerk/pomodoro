# pomo — Pomodoro for the terminal

A small, practical Pomodoro timer that runs well in Termux: focus/break cycles,
a task list, and an automatic activity log with daily stats.

> **Status:** Phase 1, in progress. See [`TASKS.md`](TASKS.md) for the ordered plan.

## Why Node.js (and no dependencies)

The app is written in plain JavaScript (ES modules) for Node.js and uses **zero
npm packages**:

| Need | Solution | Why |
| --- | --- | --- |
| Runtime | Node.js ≥ 22.5 | Already present in this Termux environment; Python was not installed and `pkg install` pulls ~100 MB. |
| Storage | `node:sqlite` (built in) | Real SQL, transactions, no native build step, nothing to compile on-device. |
| Tests | `node --test` (built in) | No test framework to install. |
| CLI | `process.argv` | The command surface is small; a parser library would be overkill. |

Result: `git clone` and run — no `npm install`, no network, no compilation.

## Requirements

- Node.js **22.5+** (checked with `node -v`)
- Termux users: `pkg install nodejs` if Node is missing
- Optional: `pkg install termux-api` for Android notifications (the terminal bell
  is used as a fallback)

## Install & run

```bash
cd pomodoro
node src/main.js --help      # or: npm start -- --help
```

Optionally link the `pomo` command:

```bash
npm link        # then: pomo --help
```

## Usage (available now)

```bash
pomo --version     # print the version
pomo help          # list commands
pomo config        # show effective durations and file paths
```

Timer, task and log commands arrive in later tasks — see `TASKS.md`.

## Configuration

All settings come from `POMODORO_*` environment variables; defaults are shown
below. Invalid values are ignored (the default is used instead).

| Variable | Default | Meaning |
| --- | --- | --- |
| `POMODORO_FOCUS_MINUTES` | `25` | Length of a focus session |
| `POMODORO_SHORT_BREAK_MINUTES` | `5` | Length of a short break |
| `POMODORO_LONG_BREAK_MINUTES` | `15` | Length of a long break |
| `POMODORO_LONG_BREAK_EVERY` | `4` | Focus sessions before a long break |
| `POMODORO_AUTO_START` | `false` | Start the next phase automatically |
| `POMODORO_NOTIFY` | `true` | Desktop/terminal notifications |
| `POMODORO_HOME` | `~/.local/share/pomodoro` | Where the database and state file live |

Example:

```bash
export POMODORO_FOCUS_MINUTES=50
export POMODORO_SHORT_BREAK_MINUTES=10
```

## Project structure

```
pomodoro/
├── bin/pomo.js          # executable wrapper
├── src/
│   ├── main.js          # CLI entry: arg parsing, help, dispatch
│   ├── config.js        # all defaults, env parsing, paths
│   ├── core/            # business logic, no I/O or terminal output
│   │   ├── timer.js     #   (Task 3) pure timer state machine
│   │   ├── tasks.js     #   (Task 4) task CRUD + pomodoro counters
│   │   ├── log.js       #   (Task 5) session log + daily stats
│   │   ├── storage.js   #   (Task 2) SQLite access + migrations
│   │   └── notify.js    #   (Task 6) bell / termux-notification
│   └── ui/
│       └── cli.js       # (Task 7) countdown rendering and prompts
├── tests/               # node --test suites
├── TASKS.md             # phase 1 plan and progress
└── README.md
```

Design rule: `src/core/*` never prints to the terminal and never reads
`process.argv` — the UI can be swapped for a web or mobile front end later.

## Development

```bash
npm test        # runs node --test tests/
```

## Termux notes

- The terminal bell may be silent depending on the terminal emulator; install
  `termux-api` for real Android notifications.
- Keep the terminal in the foreground while a timer runs (Phase 1 has no
  background daemon).
