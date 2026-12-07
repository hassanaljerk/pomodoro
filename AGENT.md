# AGENT.md — working state for this repository

Read this first when resuming. It records what exists, what is decided, what is
forbidden, and what to do next. `TASKS.md` is the ordered plan; this file is the
context that the plan does not carry.

Last updated: 2026-12-07 (Task 19: Material kept for behaviour only; v0.2.0 tagged)

---

## 1. Current state

| Item | State |
| --- | --- |
| Stack | Flutter 3.50 (stable), Dart 3.4+, **Material for behaviour only** (`MaterialApp`, `showModalBottomSheet`, `AlertDialog`, `TextField`), no Cupertino, Riverpod, sqflite, shared_preferences, flutter_local_notifications |
| App code | Timer driven by a pure `TimerEngine` + `TimerController` (one-shot ticker, persisted focus sessions), tasks with SQLite CRUD and rename, activity log with per-day stats, task selector on the timer, phase-end notifications |
| Repository | https://github.com/hassanaljerk/pomodoro (public) |
| Latest release | `v0.2.0` — `pomodoro-v0.2.0-arm64.apk` (17.6 MB), `-arm32.apk` (15.2 MB), release-signed. Supersedes `v0.1.1`, which predates the data layer |
| Signing | Release-signed, certificate `CN=Pomodoro`, valid until 2054 |
| CI | `analyze` → `test` (66 tests) → `build apk --release --split-per-abi` → release |
| Next step | the on-device checks (Tasks 8 and 14) |
| Design | `MaterialApp` + a `ThemeData` built from the tokens; Material supplies behaviour (bottom sheets, dialogs, text fields, localisations), never looks |

Done: Task 1 (Flutter migration), Tasks 2–9 (settings + sheet, storage, engine,
controller, tasks, activity, notifications, UI polish), Task 10 (Android
config), Task 11 (analyze clean, 66 tests), Task 12 (workflow), Task 13 (docs),
Task 14 (first release), Task 15 (analyzer override removed), Task 16 (signing +
shrinking), Task 17 (signed splits), Task 18 (custom design system), Task 19
(Material components behind the custom skin).
Open: the on-device notification check (Task 8) and the end-to-end install check
(Task 14).

## 2. Hard rules

1. **Never change the release keystore password.** The owner set it and wants it
   kept as is, even if a security review suggests rotating it. Do not propose
   changing it again; do not re-encrypt the keystore.
2. **Never commit key material.** `*.jks`, `*.p12`, `*.pem`, `key.properties` are
   gitignored; the keystore lives outside the repo at `../keys/`.
3. **One task at a time.** Implement, verify, tick the box in `TASKS.md`, commit.
4. **Business logic stays out of widgets.** `domain/` and `data/` must not import
   `flutter/material.dart`.
5. **No code generation.** No `build_runner`, no Drift. `sqflite` with hand-written
   SQL is the chosen storage layer.
6. **Never claim something is verified when it was not.** There is no Flutter SDK
   in this Termux environment — `flutter analyze`/`flutter test` only run in CI.
   Say "CI is the compile check", not "it works".
7. **Material is allowed for behaviour, not for looks.** `MaterialApp`,
   `showModalBottomSheet`, `AlertDialog` and `TextField` are in use because they
   bring localisations, focus traps, the keyboard inset and IME behaviour that
   are not worth re-implementing. Still forbidden: `Scaffold`, `AppBar`, `Card`,
   `ElevatedButton`, `TextButton`, `FloatingActionButton`, `SnackBar`,
   `Switch`, `NavigationBar`, `Dismissible`, `Icons` and any Material colour or
   elevation. Screens stay built from `Container`, `Row`, `Column`, `Stack`,
   `CustomPaint`, `GestureDetector`, `AnimatedContainer`, `SafeArea`, and every
   Material surface is restyled from `core/design` (`backgroundColor:
   AppColors.surfaceRaised`, `elevation: 0`, hairline `RoundedRectangleBorder`).
   `grep -rn "flutter/material.dart" lib` must only match the five files that
   legitimately need it — `app.dart`, `glass_text_field.dart`, `settings_sheet.dart`,
   `timer_screen.dart`, `tasks_screen.dart` — and each carries an
   `// ignore_for_file: deprecated_member_use` for the 3.50 import rename.

## 3. Environment facts (Termux on Android)

- No Flutter, no Dart, no Java, no Gradle locally. `pkg install openjdk-17` stalled
  for 30 min and was abandoned; `openssl-tool` is installed instead.
- `android/` is **not committed**. CI generates it with
  `flutter create --platforms=android` and then runs
  `node tool/configure_android.mjs`, which applies:
  label/permissions, release signing config, `isMinifyEnabled`/`isShrinkResources`,
  ProGuard rules, and the Maven mirror.
- Because `android/` is generated, Gradle changes go in the script, never in a
  checked-in `build.gradle`.
- The built APK reports `minSdkVersion 24`, `targetSdkVersion 36`, `compileSdk 36`
  and v2-only signing (v1 is dropped at minSdk ≥ 24). Read these from the APK
  with `aapt2 dump badging`, never from a doc: the README claimed API 21 until
  Task 20 checked.
- GitHub CLI is authenticated as `hassanaljerk` with `repo` + `workflow` scopes.

## 4. Signing

- Keystore: `../keys/pomodoro-upload.p12` (PKCS12, alias `upload`,
  `CN=Pomodoro`, 2048-bit RSA, expires 2054). Created with `openssl`, because no
  JDK was available.
- Repository secrets: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
  `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.
- `tool/configure_android.mjs` writes `storeType=PKCS12` into `key.properties`;
  the Gradle block reads it. Without secrets the build falls back to the debug
  key so forks still build.
- CI verifies with `apksigner` and logs the certificate DN.

## 5. CI pitfalls already paid for

| Symptom | Cause | Fix in place |
| --- | --- | --- |
| `Unresolved reference 'util'` in `build.gradle.kts` | Gradle Kotlin DSL binds `java` to the Java plugin extension | top-level `import java.util.Properties` |
| `HTTP 429` from `repo.maven.apache.org` | shared runner IPs are rate-limited | Google's Maven Central mirror prepended in `settings.gradle.kts` |
| `Not a signed jar file` | `keytool -printcert -jarfile` cannot read v2/v3 APKs | use `apksigner verify --print-certs` |
| `flutter analyze` fails on `deprecated_member_use` | Flutter 3.50 deprecates `package:flutter/material.dart` | per-file `// ignore_for_file: deprecated_member_use` in the five files that import it (Task 19); the durable fix is the `material_ui` rename, Task 15 |
| `The named parameter 'pageRouteBuilder' isn't defined` | it exists on `WidgetsApp`, not on `MaterialApp` | drop it and take the default `MaterialPageRoute`; the app has one route, so the transition does not matter |
| APK 42 MB | one universal APK | `--split-per-abi`, two assets |

## 6. Releasing

```bash
# bump version: pubspec.yaml `version:` and AppConstants.appVersion
git tag v0.2.1 && git push origin v0.2.1
```

Tag pushes publish; `workflow_dispatch` only produces an artifact. The APK names
come from `pubspec.yaml`, so bump both places or the release name and the file
name disagree.

The release body is `.github/release-notes.md` rendered with `{{VERSION}}` and
`{{MIN_ANDROID}}`; the Android floor is read from the built APK with
`aapt2 dump badging`, so it cannot drift from the build. `SHA256SUMS.txt` is
published next to the APKs. Edit the markdown, not the workflow, when the
download page needs different words.

## 7. Design system (frontend-design skill)

The `frontend-design` skill is vendored at `.codebuddy/skills/frontend-design/`.
Use it for every UI task: write a short design plan first, check it against the
generic defaults the skill lists, then build.

[`docs/design.md`](docs/design.md) is the binding brief: tokens, type scale, 8pt
spacing, component map and motion rules.

Layout of the UI code:

```
lib/core/design/     app_colors, app_spacing, app_text_styles
lib/core/widgets/    pressable, glass_panel, app_button, app_icon,
                     pill_nav, glass_text_field, ring_progress
lib/features/shell/  app_shell (background + tabs + pill nav)
```

Rules that keep it consistent: one accent, one filled control per screen, no
shadows except the accent glow, no cards, hierarchy by opacity, motion only on
action or state change. If a new screen needs a container, it uses `GlassPanel`
rather than inventing a second surface style.

Material components are allowed only where the framework is doing real work, and
they must be re-skinned from the tokens:

| Component | Where | What stays ours |
| --- | --- | --- |
| `MaterialApp` + `ThemeData` | `app.dart` | every colour, radius and text style; splash/highlight off; `Material` is transparent |
| `showModalBottomSheet` | settings, task picker | transparent sheet background, `elevation: 0`, our `Container` inside |
| `AlertDialog` | rename task | `surfaceRaised`, hairline border, `elevation: 0`, `Pressable` actions |
| `TextField` | `GlassTextField`, rename dialog | fill, hairline border, accent focus, our type scale |

## 8. Data and state

```
lib/core/database/app_database.dart    schema v1 (tasks, sessions), PRAGMA foreign_keys
lib/core/database/database_providers   appDatabase / taskRepository / sessionRepository
lib/core/clock.dart                    clockProvider — the only place DateTime.now is read
lib/core/notifications/                NotificationService + Local/Noop implementations
lib/features/<feature>/{domain,data,application,presentation}
```

- Riverpod 2 without codegen: `Notifier` for settings and the timer,
  `AsyncNotifier` for tasks and activity. No `StateNotifier`, no `.g.dart`.
- `TimerEngine` takes `now` on every call and never reads the clock; the
  controller is the only place that does (`clockProvider`), which is what makes
  a 25-minute phase testable in 60 ms.
- Widget tests override `taskRepositoryProvider`, `sessionRepositoryProvider`
  and `notificationServiceProvider` with the fakes in
  `test/support/fake_repositories.dart`; database tests use
  `sqflite_common_ffi` against a temp file.
- A skipped phase is reported with `completed: false` and never written to the
  log.
- `flutter_local_notifications` needs core-library desugaring; that patch lives
  in `tool/configure_android.mjs` (`patchDesugaring`), not in a checked-in
  Gradle file.

## 9. How to resume

1. Read `TASKS.md`, find the first unchecked task.
2. Read the relevant feature folder under `lib/features/`.
3. Implement the task only, run what can be run locally (nothing Dart-specific),
   then push and let CI verify.
4. Tick the box, note anything surprising here, commit with a conventional message.
