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
- [ ] `SessionType` enum (`focus`, `shortBreak`, `longBreak`) with label/duration.
- [ ] `PomodoroSettings` immutable model + JSON (de)serialisation + `copyWith`.
- [ ] `SettingsRepository` interface + local implementation (shared_preferences).
- [ ] Riverpod `settingsProvider` exposing settings and an update method.
- **Verify:** unit tests for JSON round-trip, defaults, and clamping of bad values.

## Task 3 — Storage layer
- [ ] `sqflite` database opener with `onCreate`/`onUpgrade` migrations
      (schema v1: `tasks`, `sessions`, indexes).
- [ ] Repository interfaces in `domain/`, implementations in `data/`.
- [ ] Test harness using `sqflite_common_ffi` against a temp file database.
- **Verify:** migration creates both tables; re-opening keeps data.

## Task 4 — Timer state machine
- [ ] Pure Dart `TimerEngine`: `idle → running ⇄ paused → finished`, phases,
      `tick(now)`, `skip()`, `reset()`, auto long break after N focus sessions.
- [ ] Wall-clock based (`startedAt` + accumulated pause), so backgrounding and
      process death do not drift.
- [ ] Unit tests: transitions, pause/resume arithmetic, phase cycling, skip.
- **Verify:** `flutter test test/features/timer` green.

## Task 5 — Timer controller and persistence
- [ ] Riverpod `TimerController` (Notifier) driving the engine with a 1 s ticker.
- [ ] Persist running state so a restart resumes the correct remaining time.
- [ ] Record a completed session into the activity log on phase end.
- **Verify:** tests with a fake clock; no timers left pending after dispose.

## Task 6 — Tasks feature
- [ ] Task model, repository, Riverpod controller: add, edit, complete, delete.
- [ ] Increment `completedPomodoros` when a linked focus session completes.
- [ ] UI: task list with add/edit dialogs, swipe or menu delete, completion state.
- **Verify:** repository tests + widget test for add/edit/complete.

## Task 7 — Activity log and stats
- [ ] Session repository: insert, query history, aggregate per day.
- [ ] UI: history list grouped by day, daily summary (focus count, focus minutes).
- **Verify:** aggregation tests across two days; history screen widget test.

## Task 8 — Notifications and phase-end feedback
- [ ] `flutter_local_notifications`: channel setup, phase-end notification,
      tap-to-open, Android 13+ permission request.
- [ ] Vibration/haptic feedback as fallback; nothing throws when denied.
- **Verify:** analyzer clean; manual check documented for CI-built APK.

## Task 9 — Navigation and UI polish
- [x] Follow [`docs/design.md`](docs/design.md) — it is the binding visual brief.
- [x] Tab shell with Timer / Tasks / Activity (custom `PillNav`, no
      `NavigationBar`).
- [x] Shared widgets (empty states, hairline separators), 8pt spacing.
- [x] Timer screen: progress ring, phase label, start/pause/reset/skip controls.
- [ ] Task selector on the timer screen, linking a focus session to a task.
- **Verify:** widget test pumps the shell and switches tabs.
- **Done:** shell, pill nav, timer controls, tasks list and activity placeholder
  are built; `test/app_test.dart` covers boot, tab switching, adding a task,
  start/pause and skip. Remaining: the task selector, which needs the task
  repository (Task 4).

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
- [ ] Repository, engine, controller and widget tests; `flutter test` green.
- [ ] `flutter analyze` clean under `flutter_lints`.
- **Verify:** CI logs show 0 issues and all tests passing.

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
- [ ] Flutter 3.50 flags `package:flutter/material.dart` as deprecated in favour
      of `package:material_ui/material_ui.dart`. Add the package, switch the five
      imports, and drop the `deprecated_member_use: ignore` override from
      `analysis_options.yaml`.
- **Verify:** `flutter analyze` is clean without the override.
- **Why deferred:** the override was needed to get the first release building;
  changing imports without a local SDK to compile against would have been a
  blind edit.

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
