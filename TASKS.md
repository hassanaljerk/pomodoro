# Pomodoro — the 26-task redesign

> Phase 3 (QIMMAH, 0.4.0) is appended at the end of this file.

Visual north star: *teenage engineering* — precision hardware / editorial
catalogue. Flat surfaces, 1px hairlines, no shadows in the chrome, 4dp radius,
very thin large numerals, quiet labels, one chromatic colour per mode.
Full localisation (English + Arabic RTL) is the top priority.

Rules: one task at a time, in order. Tick a sub-step when it is done, tick the
task only after CI is green and the work is committed. Update `AGENTS.md` in the
same commit. If a task blocks, mark it `[!]` with the reason and come back.

## Checklist

- [x] Task 1: Foundation
  - [x] Colour tokens (dark/light), spacing 4dp, radii, type scale, motion tokens
  - [x] `AppTheme` scope + `AppAccent` ThemeExtension + 500ms accent tween
  - [x] Migrate shell and shared widgets to tokens; layout unchanged
  - [x] Settings screen skeleton behind the sliders icon (Language, Appearance, Scene, Timer, Sound and haptics, Accessibility)
  - [x] `NOTES.md` with the design and engineering decisions
  - [x] CI green, commit (run 47987049215)
- [x] Task 2: Arabic language and RTL
  - [x] Add `flutter_localizations` + `intl`; ARB `app_en.arb` / `app_ar.arb`
  - [x] Localisation generator (`tool/gen_l10n.mjs`) and committed Dart output
  - [x] Language setting System / English / العربية, persisted
  - [x] Bundle IBM Plex Sans Arabic 200–500; Arabic type scale
  - [x] Replace every visible string on every screen, dialog, empty state, notification
  - [x] RTL audit: directional padding, mirrored icons, nav order, dial direction
  - [x] Latin tabular digits inside Arabic; plural forms
  - [x] Widget test for RTL + overflow on 360x640
  - [x] CI green, commit (run 47989062680)
- [x] Task 3: Redesign Timer, Tasks and Activity
  - [x] Timer: 60-tick dial, needle, mode label, thin digits, blinking colon, task chip
  - [x] Timer: three-segment mode control, session squares, reset / start / skip row (durations stay in Settings)
  - [x] Tasks: Today / Week / Overdue, expandable add form, hairline rows, checkbox animation
  - [x] Tasks: play button wiring (task → focus length → Timer), move to today, empty states
  - [x] Activity: today minutes, record block, 7-day chart, session list, stat cells
  - [x] Global: flat hairline nav with sliding indicator
  - [x] Task schema v2 (`scheduled_at`, `duration_minutes`) + migration test
  - [x] CI green, commit (run 48006471262)
- [x] Task 4: Animation and micro-interactions
  - [x] Tick sweep-in, needle tween, mode transition, breathing Start
  - [x] Screen transition, nav spring, list stagger, checkbox draw, strike-through
  - [x] Activity bars grow + numbers count up, completion beat/haptic/chime
  - [x] Reduce-motion variants for every animation
  - [x] CI green, commit (run 48007759755)
- [x] Task 5: Scene engine
  - [x] `Scene` / `SceneState` / `SceneCache` / registry / thumbnails
  - [x] `SceneView`: one ticker, RepaintBoundary, timestamp-driven p, pause on background
  - [x] Scrim, break variant, finale, cross-fade, reduce motion
  - [x] Auto quality + 150 particle cap + cached paints
  - [x] Scene picker (live thumbnails, random, none) + persistence
  - [x] Developer tools behind 5 taps on the version
  - [x] Quiet background for Tasks / Activity / Settings
  - [x] Placeholder scene + CI green, commit (run 48009422579)
- [x] Task 6: Scene "Melting ice" (الجليد الذائب)
- [x] Task 7: Scene "Sun journey" (رحلة الشمس)
- [x] Task 8: Scene "Burning candle" (الشمعة)
- [x] Task 9: Scene "Growing plant" (النبتة)
- [x] Task 10: Scene "Rising tide" (المد)
- [x] Task 11: Scene "Moon night" (ليل القمر)
  - [x] Seeded star field, twinkle, moon rise, crescent, two hills
  - [x] Finale shooting star, break full moon, cached paints
  - [x] CI green, commit (run 48014778670)
- [x] Task 12: Scene "Rain clearing" (انحسار المطر)
  - [x] Seeded drops thinning with progress, warm break from the corner
  - [x] Ground hairline, three puddles, finale drop ring, break dry
  - [x] CI green, commit (run 48015912585)
- [x] Task 13: Scene "Hourglass" (الساعة الرملية)
  - [x] Stroked glass, upper bulb draining under a clip, cone pile below
  - [x] Thread while sand remains, flat caps and a hairline stand
  - [x] Finale ring at the last grain, seeded grit, break = still glass
  - [x] CI green, commit (run 48017028182)
- [x] Task 14: Scene "Snowy village" (القرية الثلجية)
  - [x] Two-curve hill with a snow edge, five seeded houses on the ridge
  - [x] Lit windows, snow-capped roofs, smoke from alternate chimneys
  - [x] Seeded flakes with sideways drift, finale white veil
  - [x] CI green, commit (run 48018190106)
- [x] Task 15: Scene "Cooling coffee" (القهوة)
  - [x] Cup from above: saucer ring, wall, coffee disc and a light arc
  - [x] Three steam curls that thin out as the heat leaves, ripple arc
  - [x] Finale wisp, break = cold and still
  - [x] CI green, commit (run 48019108647)
- [x] Task 16: Scene "Rocket launch" (الصاروخ)
  - [x] Pad, hairline legs, fixed tower with rungs, altitude ticks
  - [x] Two-layer plume with a clock-driven flicker, trail back to the pad
  - [x] Finned body and nose cone, finale shock ring, break = cold on the pad
  - [x] CI green, commit (run 48019942453)
- [x] Task 17: Scene "Mountain hike" (تسلق الجبل)
  - [x] Far ridge, near mountain with one summit, hairline outline
  - [x] Switchback trail walked by distance, accent behind, hairline ahead
  - [x] Walker dot with halo, summit flag, drifting clouds, finale ring
  - [x] CI green, commit (run 48023956812)
- [x] Task 18: Scene "Fireflies in a jar" (اليراعات)
  - [x] Glass jar with a lid, one wall highlight, shelf hairline
  - [x] Seeded swarm with per-fly orbit, speed and blink, energy follows the phase
  - [x] Finale gathers the swarm, break dims it; fewer flies on the low tier
  - [x] CI green, commit (run 48025512389)
- [x] Task 19: Scene "Calligraphy" (الخط العربي)
  - [x] Cubic spine sampled with PathMetrics into a tapered ribbon
  - [x] The stroke is written by progress; a nib sits at the tip
  - [x] Ruled baseline, the dot lands at the end, finale ring, break complete
  - [x] CI green, commit (run 48027164471)
- [x] Task 20: Scene "Solar eclipse" (الكسوف)
  - [x] Sun disc, moon disc in the sky tone, corona ring driven by coverage
  - [x] Stars fade in near totality, horizon hairline with a light band
  - [x] Totality lands at the end, finale ring, break = whole sun
  - [x] CI green, commit (run 48028152161)
- [x] Task 21: Scene "Train journey" (القطار)
  - [x] Two ridges, poles and sleepers scroll at their own speeds
  - [x] Held train: body, waist stripe, four lit windows, wheels
  - [x] Smoke puffs, headlight wedge, finale at the end of the line
  - [x] CI green, commit (run 48029796672)
- [x] Task 22: Scene "Aurora" (الشفق القطبي)
  - [x] Three sine bands with gradient fills and a bright top edge
  - [x] Hues rotated from the mode accent, drifting with the clock
  - [x] Stars in the dark, solid ridge, finale arc, still sky on a break
  - [x] CI green, commit (run 48030709521, rerun after a Gradle plugin timeout)
- [x] Task 23: Scene "Filling glass" (الكأس)
  - [x] Tapered tumbler, clipped fill, surface line and shallow ellipse
  - [x] Seeded bubbles rising, left-wall highlight, five measure ticks
  - [x] Final drop and ripple at the mark, break = empty with a hanging drop
  - [x] CI green, commit (run 48035616566)
- [x] Task 24: Settings and persistence
  - [x] Language, appearance, scene, timer defaults, sound/haptics, reduce motion, keep awake
  - [x] Reset all data with confirmation
  - [x] Persist everything; migrate old settings
  - [x] Phase-end + ongoing notification; end timestamp survives background/kill
  - [x] CI green, commit (run 48037311804, 109 tests)
- [x] Task 25: App style presets
  - [x] Industrial, Paper, Glass, Neon, Block token sets
  - [x] 400ms cross-fade on switch; scenes keep their colours
  - [x] Picker in Settings
  - [x] CI green, commit (run 48038823963, 118 tests)
- [x] Task 26: QA and polish
  - [x] Analyze + all tests; timer, restart, RTL widget tests
  - [x] 360x640 / large phone, EN/AR, dark/light, font scale 1.3
  - [x] Profile heavy scenes; fix dropped frames
  - [x] Remove dead code; update README, NOTES, AGENTS, TASKS
  - [x] Release build + size report (arm64 18.4 MB, arm32 16.3 MB)
  - [x] CI green, commit (run 48042828780, 135 tests)

---

## Scene definition of done (applies to Tasks 6–23)

Registered with English + Arabic names; correct at p = 0, 0.25, 0.5, 0.75, 1 and
at p = 1 after restart; deterministic from the seed; ambient motion while
running; a finale; a thumbnail; readable text on top in dark and light; no frame
drops; good in portrait at 360x640 and tall phones; checked with the developer
scrubber. Break variant is automatic (cooler, slower, shorter finale).

---

# Archive — Phase 1 plan (all completed, kept for history)

Phase 1 ended with `v0.2.0`. The checkboxes below are the original plan and its
outcomes; the redesign above supersedes the visual brief but not the data,
timer or release decisions recorded here.

# Pomodoro — Flutter Phase 1 Tasks

Sequential plan for the Flutter rewrite. One task at a time: implement, verify,
tick the box, commit.

Legend: `[ ]` pending · `[x]` done and verified

## Decision log

**2026-12-05 — Option B: reset the code, keep the repository.**
The previous iteration was a zero-dependency Node.js CLI (`src/config.js`,
`src/main.js`, `bin/pomo.js`, `node --test` suites). Nothing in it survives the
move to Flutter: argument parsing, env-var configuration and terminal output are
all replaced by widgets, `SharedPreferences`-style settings and platform
notifications. Rewriting it in Dart would have been a port, not a migration, and
keeping the files around would mislead anyone reading the tree. What was kept:
the Git repository and its history, the agreed defaults (25 / 5 / 15 minutes,
long break every 4 focus sessions), the "configuration in one place" rule, and
the shape of this task list. The removal is a single explicit commit
(`refactor!: replace Node CLI scaffold with Flutter app`) so history stays
readable.

**2026-12-07 — Material returns for behaviour, not for looks (Task 19).**
The owner asked for Material's interactive components back. The custom
bottom sheets and the `EditableText` field had been re-implementing focus traps,
keyboard insets, selection handles and IME behaviour, and the gaps showed up in
edge cases (dragging a sheet over a scrollable list, the caret in a long title).
Material now supplies `MaterialApp`, `showModalBottomSheet`, `AlertDialog` and
`TextField`; everything visible is still the token system, with transparent
sheet backgrounds, `elevation: 0`, `surfaceRaised` fills and hairline borders.
The design system itself does not move: same colours, same 8pt scale, same type,
same primitives.

---

## Task 1 — Cleanup and Flutter scaffolding foundation
- [x] Delete the Node stack: `src/`, `tests/`, `bin/`, `package.json`.
- [x] Create the Flutter project layout: `pubspec.yaml`, `analysis_options.yaml`,
      `.gitignore` (Flutter flavour), `lib/`, `test/`.
- [x] `lib/main.dart` + `lib/app.dart`: `ProviderScope`, `MaterialApp`, Material 3
      light/dark themes, system theme mode.
- [x] `lib/core/constants/app_constants.dart`: app name, version, default
      durations, long-break interval, database name — the single config source.
- [x] `lib/core/theme/app_theme.dart`: seeded M3 light and dark `ThemeData`.
- [x] Feature-first skeleton with `data/`, `domain/`, `presentation/` per feature,
      plus a placeholder `TimerScreen` so the app boots.
- [x] Tests: constants sanity test + widget smoke test.
- [x] Rewrite `README.md` for the Flutter project (structure, storage choice,
      how the app is built).
- **Verify:** tree matches the documented structure; no JavaScript remains;
  `pubspec.yaml` declares only resolvable, caret-pinned deps; every Dart file
  imports resolve within the tree; CI (`flutter analyze` + `flutter test`) is the
  real compile check.
- **Done:** Node files removed; 4 Dart sources + 2 test suites added; all
  `package:pomodoro/...` imports resolve; no `.js`/`package.json` left. Not yet
  compiled locally — no Dart SDK in Termux, so Task 11/12 (CI) is the first real
  `analyze`/`test` run.
- **Note:** the `android/` platform folder is intentionally not committed (no
  `flutter create` available here and the Gradle wrapper is a binary). Task 10
  generates it in CI and patches it via `tool/configure_android.mjs`.

## Task 2 — Settings and core models
- [x] `SessionType` enum (`focus`, `shortBreak`, `longBreak`) with label/duration.
- [x] `PomodoroSettings` immutable model + JSON (de)serialisation + `copyWith`.
- [x] `SettingsRepository` interface + local implementation (shared_preferences).
- [x] Riverpod `settingsProvider` exposing settings and an update method.
- **Verify:** unit tests for JSON round-trip, defaults, and clamping of bad values.
- **Done:** `SettingsController` is a `Notifier` seeded from
  `initialSettingsProvider`, which `main()` overrides with the value read before
  the first frame — so there is no loading state on screen. Writes are
  fire-and-forget: the in-memory value changes at once and a failed write cannot
  block the UI. Tests cover defaults, round-trip, range rejection, numeric
  strings, wrong types and `copyWith`. A settings sheet (focus / short break /
  long break / long-break interval, auto-start, notifications) opens from the
  timer header and is disabled while a phase is running, because applying a new
  duration rebuilds the engine.

## Task 3 — Storage layer
- [x] `sqflite` database opener with `onCreate`/`onUpgrade` migrations
      (schema v1: `tasks`, `sessions`, indexes).
- [x] Repository interfaces in `domain/`, implementations in `data/`.
- [x] Test harness using `sqflite_common_ffi` against a temp file database.
- **Verify:** migration creates both tables; re-opening keeps data.
- **Done:** `AppDatabase` takes an injectable path/factory, enables
  `PRAGMA foreign_keys` in `onConfigure` and creates `tasks` + `sessions` with
  `idx_sessions_started_at` / `idx_sessions_task`. `SqfliteTaskRepository` and
  `SqfliteSessionRepository` implement the interfaces. Tests run the real schema
  through `sqflite_common_ffi` and cover schema creation, FK enforcement,
  reopen-persistence, ordering, limits, date ranges and `ON DELETE SET NULL`.

## Task 4 — Timer state machine
- [x] Pure Dart `TimerEngine`: `idle → running ⇄ paused → finished`, phases,
      `tick(now)`, `skip()`, `reset()`, auto long break after N focus sessions.
- [x] Wall-clock based (`startedAt` + accumulated pause), so backgrounding and
      process death do not drift.
- [x] Unit tests: transitions, pause/resume arithmetic, phase cycling, skip.
- **Verify:** `flutter test test/features/timer` green.
- **Done:** the engine never reads the clock — every method takes `now`, and
  remaining time is `phaseLength - (accumulated + now - runStartedAt)`. `tick()`
  returns a `CompletedPhase` or null; `skip()` returns one flagged
  `completed: false` so it is never logged. Four completed focus phases lead to a
  long break, which resets the cycle.

## Task 5 — Timer controller and persistence
- [x] Riverpod `TimerController` (Notifier) driving the engine with a 1 s ticker.
- [x] Persist running state so a restart resumes the correct remaining time.
- [x] Record a completed session into the activity log on phase end.
- **Verify:** tests with a fake clock; no timers left pending after dispose.
- **Done:** `TimerController` arms a **one-shot** timer after each tick and only
  while running, so nothing is scheduled while paused or idle. `clockProvider`
  and `tickIntervalProvider` are injectable, which lets a test finish a
  25-minute phase in 60 ms. A completed focus phase is written to `sessions`,
  bumps the linked task's counter, and invalidates the activity/tasks providers.
  **Not yet done:** resuming a running timer across a process restart — the
  engine supports it (it is wall-clock based) but nothing persists the snapshot.

## Task 6 — Tasks feature
- [x] Task model, repository, Riverpod controller: add, edit, complete, delete.
- [x] Increment `completedPomodoros` when a linked focus session completes.
- [x] UI: task list with add/edit dialogs, swipe or menu delete, completion state.
- **Verify:** repository tests + widget test for add/edit/complete.
- **Done:** add through the field, rename by tapping the title (custom sheet),
  complete through the circle, delete through the close glyph. A badge shows how
  many focus sessions a task has collected. No swipe-to-delete: that would need
  the Material `Dismissible`.

## Task 7 — Activity log and stats
- [x] Session repository: insert, query history, aggregate per day.
- [x] UI: history list grouped by day, daily summary (focus count, focus minutes).
- **Verify:** aggregation tests across two days; history screen widget test.
- **Done:** `ActivityStats.fromSessions` groups completed focus phases by local
  day (dates normalised to UTC so DST cannot shift a day), ignores breaks and
  zero-length skips, and exposes today + all-time totals. The screen shows three
  stats and a day list labelled "Today" / "Yesterday" / the date.

## Task 8 — Notifications and phase-end feedback
- [x] `flutter_local_notifications`: channel setup, phase-end notification,
      tap-to-open, Android 13+ permission request.
- [x] Vibration/haptic feedback as fallback; nothing throws when denied.
- **Verify:** analyzer clean; manual check documented for CI-built APK.
- **Done:** `NotificationService` abstraction with `LocalNotificationService`
  (high-importance channel, permission requested on the first start) and a
  `NoopNotificationService` for tests. Every platform call is caught, so a
  denied permission or a missing plugin cannot stop the timer. The Gradle step
  now enables core-library desugaring, which the plugin needs for `java.time`.
- **Still manual:** on-device check of the notification and the permission
  prompt.

## Task 9 — Navigation and UI polish
- [x] Follow [`docs/design.md`](docs/design.md) — it is the binding visual brief.
- [x] Tab shell with Timer / Tasks / Activity (custom `PillNav`, no
      `NavigationBar`).
- [x] Shared widgets (empty states, hairline separators), 8pt spacing.
- [x] Timer screen: progress ring, phase label, start/pause/reset/skip controls.
- [x] Task selector on the timer screen, linking a focus session to a task.
- **Verify:** widget test pumps the shell and switches tabs.
- **Done:** the selector is a pill under the ring that opens a sheet built from
  `showGeneralDialog` + `Container` (not `showModalBottomSheet`), listing tasks
  with the current one checked.

## Task 10 — Android configuration
- [x] `tool/configure_android.mjs`: generate `android/` from the Flutter template,
      then patch app label, `applicationId`, `minSdk`, and notification/vibrate
      permissions in the manifest.
- [x] Launcher icon placeholder.
- **Verify:** manifest reviewed; `flutter build apk --release` succeeds in CI.
- **Done (pulled forward):** `tool/configure_android.mjs` sets the label to
  `Pomodoro` and injects `POST_NOTIFICATIONS`, `VIBRATE` and
  `RECEIVE_BOOT_COMPLETED`; `applicationId` is `com.aljerk.pomodoro` from
  `flutter create --org com.aljerk`. The default Flutter launcher icon is used
  until a real asset is added. `minSdk` is the template default (21+), which
  satisfies `flutter_local_notifications`.

## Task 11 — Test suite completion
- [x] Repository, engine, controller and widget tests; `flutter test` green.
- [x] `flutter analyze` clean under `flutter_lints`.
- **Verify:** CI logs show 0 issues and all tests passing.
- **Done:** run `47570817156` — `flutter analyze` reports no issues and 66 tests
  pass (engine arithmetic and phase cycling, controller wiring with a fake
  clock, sqflite repositories over ffi, settings round-trip, aggregation, and
  the five widget flows). The split release build also succeeds in the same
  run.

## Task 12 — GitHub Actions build and release
- [x] `.github/workflows/build-release.yml`: `v*` tags + `workflow_dispatch`,
      JDK 17, Flutter stable with cache, `pub get` → `analyze` → `test` →
      `build apk --release`.
- [x] Rename artifact to `pomodoro-<version>.apk`, upload as workflow artifact,
      publish to GitHub Releases with `permissions: contents: write`.
- **Verify:** YAML parses; tag push produces a downloadable APK.
- **Done (pulled forward):** run `47544339758` is green — analyze, test, build,
  artifact upload and release publish all pass. Two fixes were needed:
  (1) Flutter 3.50 flags `flutter/material.dart` as deprecated, handled via an
  analyzer override + Task 15; (2) Maven Central returned HTTP 429 on the first
  run, so the build step retries three times with backoff.

## Task 13 — Documentation
- [x] README: features, architecture, storage rationale, build/release steps,
      release-keystore instructions via GitHub Secrets.
- **Verify:** every command in the README matches the actual workflow.
- **Done:** README is bilingual (Arabic + English) with an honest status table,
  download/install steps, signing and secrets documentation, and a LICENSE file.
  Commands were checked against the workflow (`flutter create`, `node
  tool/configure_android.mjs`, `base64 -w 0`, tag flow).

## Task 14 — First release
- [x] Tag `v0.1.0`, push, confirm the release and APK appear on the Releases page.
- **Verify:** APK installs on device; timer, tasks and log work end to end.
- **Done:** `v0.1.0` published at
  https://github.com/hassanaljerk/pomodoro/releases/tag/v0.1.0 with
  `pomodoro-v0.1.0.apk` (43 MB, debug-signed). The repository is public.
  **Still open:** on-device install check and end-to-end use of timer/tasks/log —
  they cannot pass yet because those features are Tasks 2–9. Re-verify after
  Task 9 and cut `v0.2.0`.

## Task 15 — Follow-up: migrate off `package:flutter/material.dart`
- [x] Flutter 3.50 flags `package:flutter/material.dart` as deprecated in favour
      of `package:material_ui/material_ui.dart`. Add the package, switch the five
      imports, and drop the `deprecated_member_use: ignore` override from
      `analysis_options.yaml`.
- **Verify:** `flutter analyze` is clean without the override.
- **Done:** there was nothing left to migrate — Task 18 removed every Material
  import before this task was reached. The override was deleted and
  `flutter analyze` stayed clean, so the deprecation cannot come back without a
  new import.

## Task 16 — Release signing and APK shrinking (requested)
- [x] `tool/generate_keystore.sh`: generates a PKCS12 keystore with `keytool`,
      refuses to overwrite an existing key, and prints the exact secrets to add.
- [x] `tool/configure_android.mjs`: decodes `ANDROID_KEYSTORE_BASE64` into
      `android/app/upload-keystore.jks`, writes `android/key.properties`, and
      patches `android/app/build.gradle.kts` with a `release` signing config,
      `isMinifyEnabled`, `isShrinkResources` and ProGuard rules.
- [x] Workflow passes the four secrets to that step and verifies the resulting
      APK certificate, warning when it is still debug-signed.
- [x] `.gitignore` covers `*.jks`, `*.keystore`, `*.p12`, `*.pem`,
      `key.properties`, `upload-keystore.*`.
- **Verify:** the script was exercised against a mock of the Flutter 3.50
  template (patch, idempotency, keystore decode, manifest indentation) and fails
  loudly if the template anchors move. CI run must stay green with no secrets
  (debug fallback) and produce a release-signed APK once secrets exist.
- **Done:** run `47552658752` is green end to end. Three CI-only bugs were found
  and fixed on the way: `java.util.Properties` does not resolve in Kotlin DSL
  (needs imports), Maven Central kept returning 429 (added Google's mirror of
  Maven Central ahead of it), and `keytool -printcert -jarfile` cannot read
  v2/v3 APKs (switched to `apksigner`). The log now shows
  `certificate DN: C=US, O=Android, CN=Android Debug` plus a warning, which is
  the expected state until the secrets exist.
- **Open:** the secrets themselves. They cannot be created from here — the
  keystore needs `keytool` (no JDK in Termux) and the password must be chosen and
  backed up by the repository owner. Until they are added, releases stay
  debug-signed by design, with a warning in the workflow log.

## Task 17 — Signed release with per-ABI APK splits
- [x] Generate the app's own signing key and store it outside the repository
      (`../keys/`, PKCS12, `CN=Pomodoro`, code-signing EKU, valid to 2054).
- [x] Upload `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
      `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD` as repository secrets.
- [x] `storeType` is written into `key.properties` and read by the Gradle signing
      config, so a PKCS12 keystore loads correctly.
- [x] Build with `--split-per-abi` and publish two assets:
      `pomodoro-v<version>-arm64.apk` and `pomodoro-v<version>-arm32.apk`.
- **Verify:** the workflow log shows `certificate DN: C=US, O=Pomodoro,
  CN=Pomodoro` for both files, and each split is roughly half the universal size.
- **Note:** the keystore is the app's identity. It lives outside the repo and is
  gitignored; losing it means this `applicationId` can never be updated again.

## Task 18 — Custom UI without Material or Cupertino
- [x] Replace `MaterialApp` with `WidgetsApp`; delete the Material theme layer.
- [x] Design tokens: `core/design/app_colors.dart` (#0F1115, #181B22, #6366F1),
      `app_spacing.dart` (strict 8pt), `app_text_styles.dart` (opacity hierarchy).
- [x] Primitives: `Pressable` (scale/opacity feedback), `GlassPanel` (1px
      hairline, no shadow), `AppButton`, `GhostIconButton`, `PillNav`,
      `GlassTextField` (border + glow on focus), `RingProgress`, `AppIcon`
      (path-drawn glyphs instead of the Material icon font).
- [x] Rebuild the three tabs and the shell on those primitives.
- **Verify:** `grep -rn "flutter/material.dart" lib test` is empty; CI runs
  analyze, tests and the split build.

## Task 19 — Material back for behaviour only (owner request, 2026-12-07)
- [x] `lib/app.dart`: `WidgetsApp` → `MaterialApp`, with a `ThemeData` built
      from the tokens (no Material colour, no elevation, splash and highlight
      off) and a transparent `Material` that only forwards the body text style.
- [x] `showGeneralDialog` → `showModalBottomSheet` for the settings sheet and the
      timer's task picker, both with a transparent sheet background and our
      `Container` inside.
- [x] Rename task: custom bottom sheet → `AlertDialog` + `TextField`.
- [x] `GlassTextField` rebuilt on `TextField` with `glassInputDecoration`
      (`surface` fill, hairline border, accent focus) instead of raw
      `EditableText`.
- [x] `uses-material-design: true`; the five Material imports carry
      `// ignore_for_file: deprecated_member_use` for the 3.50 import rename.
- **Why:** the owner asked for Material's ready-made interactive components
  (sheets, dialogs, text fields) while keeping the current visual identity. The
  hand-built versions re-implemented focus traps, keyboard insets, selection
  handles and IME behaviour, and got them wrong in edge cases.
- **Verify:** `grep -rn "flutter/material.dart" lib` matches exactly the five
  files that need it; `showGeneralDialog` and `EditableText` are gone; CI runs
  analyze, the 66 tests and the split build.
- **Done:** run `47870068255` is green (analyze, 66 tests, split build,
  `apksigner` check). `v0.2.0` was tagged from the next commit and published by
  run `47871442341` with `pomodoro-v0.2.0-arm64.apk` (17.6 MB) and
  `-arm32.apk` (15.2 MB), certificate `CN=Pomodoro`. One CI-only error on the
  way: `MaterialApp` has no `pageRouteBuilder` (that parameter belongs to
  `WidgetsApp`), so the custom route was dropped for the default one.
- **Not changed:** the shell, the timer, the task list and the activity log keep
  their primitives — no `Scaffold`, `AppBar`, `Card`, `Switch`, `Icons` or
  Material colour is used anywhere.

## Task 20 — Make the release page a real download page
- [x] `.github/release-notes.md`: which split APK to take, install steps, the
      uninstall-first warning for the debug-signed `v0.1.0`, the signature and
      checksum commands, in Arabic and English.
- [x] The workflow renders it with `{{VERSION}}` and `{{MIN_ANDROID}}`, and reads
      the Android floor from the APK with `aapt2 dump badging` instead of
      trusting a hand-typed number.
- [x] Publish `SHA256SUMS.txt` next to the APKs and in the workflow artifact.
- [x] `apksigner verify -v` so the log records which signature schemes were
      used — the thing to check when an install fails on an older device.
- **Why:** `v0.2.0` was published with an empty body (`generate_release_notes`
  only emits a compare link when there are pull requests), so the download page
  said nothing about which of the two APKs to install, and the README claimed
  Android 5.0 without anything having verified it.
- **Verify:** a `workflow_dispatch` run prints the detected `minSdk` and the
  checksums; the rendered body is then used for the next tag and edited into the
  existing `v0.2.0` release.
- **Done:** the APK reports `minSdkVersion:'24'`, `targetSdkVersion:'36'` and only
  the v2 signature scheme (expected at minSdk 24). The README had claimed Android
  5.0 — it now says 7.0 (API 24). The `v0.2.0` release page was rewritten from the
  template and `SHA256SUMS.txt` was attached to it.
- **Note:** `aapt2` prints `minSdkVersion:'24'`, not `sdkVersion:'24'`; the first
  parse attempt was case-sensitive and silently produced "unknown".

---

# Phase 3 — QIMMAH (0.4.0)

The owner asked for one app built from the FocusFlow interface and the working
Pomodoro logic, under the QIMMAH identity, with a spaced-repetition system and
the eighteen visual effects preserved but isolated. Work happens on branch
`qimmah`; `AGENTS.md` section 10 carries the decisions.

- [x] Merge the working logic into `focusflow_ui`: database, timer engine and
      controller, tasks, sessions, notifications, clock.
- [x] Preserve the FocusFlow originals under `design_source/focusflow/` and
      exclude them from analysis.
- [x] Schema v3: `sessions.is_review`, `sessions.review_stage`, `reviews` table
      with `UNIQUE(task_id)`; additive migration and tests.
- [x] Spaced repetition domain: 1, 3, 7, 14, 30 days; mastery at five; one row
      per task; idempotent enrolment on first completion.
- [x] Smart review length: 30% of study time, five-minute floor, 5–90 adjustable.
- [x] Review inside the timer: `setReviewPhase`, `startReview`, `isReview` in the
      snapshot, stage advances only when the countdown reaches zero.
- [x] Review tab (due / upcoming / mastered, timeline) and a due strip in Today,
      without creating a second task.
- [x] Four-section nav: Home, Tasks, Review, History, with a due dot.
- [x] Activity: review sessions separated from focus totals and per-task seconds.
- [x] QIMMAH identity: name, strings, industrial skin colours, gradient page.
- [x] Official logo wired as launcher, adaptive and round icon, and splash,
      generated from the read-only 1080×1080 master; package name and signing
      key unchanged. The About block in Settings shows the same generated copy
      as a 48 dp tile (`about-logo`), the app's only shipped image.
- [x] Isolate the eighteen scenes into `visual_effects/` (own tokens, phase,
      labels, stage, registry, gallery, paint test) and remove them from the app,
      along with the scene picker, scene settings and developer panel.
- [x] Documentation: per-effect pages, inventory, README, release notes,
      `AGENTS.md`, this file.
- [x] CI green on `qimmah` (analyze, app tests, APK build, `visual-effects` job).
      Done at run `48408163509`: 148 app tests, 15 effect tests, arm64 19.4 MB
      and arm32 17.2 MB APKs, signatures verified. No device was involved.
- [ ] On-device pass: notification permission and arrival, ongoing countdown,
      motion at 60 Hz.

---

# Phase 4 — the FocusFlow design adoption (0.4.0)

The owner named the `hassanaljerk/focusflow` repository as the design source for
the merge, so the presentation layer was rebuilt on that vocabulary. Logic,
storage, timer, reviews and notifications were not touched.

- [x] Palette and tokens: the two-stop lavender page, white 22dp cards with the
      violet bloom, `#5B3FD9 → #8A6CF5` gradient actions, the pale segmented
      track, the floating bar and the 250dp ring; `industrial` resolves to those
      values exactly, the other skins keep their palettes on the same shapes.
- [x] Shared widgets: `FfCard`, `FfHeader`, `FfCircleIcon`, `FfBadge`,
      `FfCheckDot`, `FfPill`, `FfRing`, `FfGhostButton`, `FfStat` and the drawn
      calendar-and-clock illustration; `SegmentedControl`, `PillNav` and
      `AppButton` restyled on top of them. Icons stay drawn: `AppIcon` grew
      `menu`, `search`, `send`, `calendar`, `info`, `bolt`, `clock`, `trophy`,
      `home` and `drag`.
- [x] Home: logo tile, name and tagline, phase segments, the ring with split
      numerals, the task card, the gradient start control and the session line.
- [x] Tasks: page header with the open count, quick-add card with the send
      circle, clustered task cards with a 28dp check dot, play bubble and
      remove glyph, and the due-review strip.
- [x] Review: page title with the due badge, review cards (tag, stage, due date,
      suggested length, gradient Start review pill), the five-circle schedule
      track, and a lavender card for the suggested length.
- [x] History: page title, three scorecards (all-time sessions, today's focus,
      streak), the review-session line, the week chart in a card and one card
      per logged day.
- [x] Settings: round back button, 28/800 title, bold section headings and white
      rounded rows for every value, stepper and switch; skin picker and the
      About logo kept.
- [x] Tests: the skip control moved below the fold, so `app_test` scrolls the
      home list; `design_tokens_test` pins the new accents; the Arabic layout
      test checks the stat-card labels. Dead code deleted: `tick_dial.dart` and
      `GhostIconButton`.
- [x] CI green at run `48479263609`: analyze, 149 app tests, 15 effect tests,
      arm64 19.7 MB and arm32 17.4 MB APKs, signatures verified, no device.
- [x] Tag `v0.4.0` and publish the split APKs from that CI build.
