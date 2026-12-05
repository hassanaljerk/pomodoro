# Pomodoro

A focused Pomodoro timer for Android, built with Flutter: a 25/5/15 minute cycle,
a task list that counts pomodoros, and an automatic activity log with daily stats.

> **Status:** Phase 1 in progress — scaffolding shipped, features next. The
> ordered plan lives in [`TASKS.md`](TASKS.md).
>
> **Download:** the current APK is attached to
> [Releases](https://github.com/hassanaljerk/pomodoro/releases) —
> `pomodoro-v0.1.0.apk` (debug-signed, sideload only).

---

## What it does (Phase 1 scope)

| Feature | Behaviour |
| --- | --- |
| **Timer** | Focus / short break / long break. Start, pause, resume, reset, skip. Long break every 4 focus sessions. Durations configurable. Survives backgrounding and app restarts. |
| **Tasks** | Add, edit, complete, delete. Link a task to a focus session; each completed focus session increments that task's pomodoro count. |
| **Activity log** | Every completed session is stored (type, duration, start/end, task). History screen plus per-day totals: focus sessions and focus minutes. |

## Tech stack and why

| Choice | Package | Reasoning |
| --- | --- | --- |
| UI | Flutter (Material 3) | Single codebase, native-feeling widgets, the requested target. |
| State | `flutter_riverpod` | Compile-safe DI and testable controllers without `BuildContext`; logic stays out of widgets. |
| Storage | `sqflite` (planned, Task 3) | Sessions are relational data with date-range aggregation for daily stats — SQL is the right fit. `sqflite` is small, stable, and needs **no code generation**; Drift would require `build_runner`, which cannot run in this Termux workspace, and Hive v2 is effectively unmaintained (`hive_ce` would be the only viable fork). Repositories hide the database so it can be swapped later. |
| Notifications | `flutter_local_notifications` (Task 8) | Local, offline, no server; supports channels, tap actions and Android 13+ permission flow. |
| Tests | `flutter_test` + `sqflite_common_ffi` | Repository tests run on the host without a device. |

Deliberately avoided: code generation (`build_runner`), Firebase, analytics, and
any package that would need a desktop toolchain to build.

## Project structure

Feature-first, with a `data / domain / presentation` split inside each feature.
`domain` holds models and interfaces, `data` holds implementations (SQLite,
preferences), `presentation` holds screens, widgets and Riverpod controllers.
Business logic never imports Flutter widgets.

```
lib/
├── main.dart                     # entry point: ProviderScope + runApp
├── app.dart                      # MaterialApp, themes, initial route
├── core/
│   ├── constants/app_constants.dart   # defaults, durations, ids — one source of truth
│   ├── theme/app_theme.dart           # Material 3 light + dark
│   └── utils/                         # small shared helpers
└── features/
    ├── timer/
    │   ├── data/                 # persisted timer state
    │   ├── domain/               # TimerEngine (pure Dart state machine)
    │   └── presentation/         # TimerScreen, widgets, controller
    ├── tasks/{data,domain,presentation}
    ├── activity_log/{data,domain,presentation}
    └── settings/{data,domain,presentation}
test/
├── app_test.dart                 # widget smoke tests
├── core/
└── features/
```

Rule of thumb: if a file needs `BuildContext`, it belongs in `presentation`.

## Requirements

- Flutter **3.22+** (stable) and Dart **3.4+**
- For local Android builds: Android SDK + JDK 17
- This repository does **not** vendor the `android/` platform folder — it is
  generated from the Flutter template and patched in CI (see *Building*), which
  keeps template churn out of the diff.

## Getting started

```bash
flutter pub get
flutter analyze
flutter test
```

To run on a device or emulator, generate the platform folder first (it is not
committed):

```bash
flutter create --platforms=android --project-name pomodoro .
flutter run
```

## Building the APK

Locally:

```bash
flutter build apk --release     # → build/app/outputs/flutter-apk/app-release.apk
```

In CI: `.github/workflows/build-release.yml` builds on every `v*` tag and on
manual dispatch, then attaches `pomodoro-<version>.apk` to a GitHub Release.

## Releasing

```bash
git tag v0.1.0
git push origin v0.1.0
```

The workflow then runs `flutter analyze`, `flutter test`, builds the release APK
and publishes it to **Releases** on the repository page, where the APK can be
downloaded directly. You can also trigger a build without tagging via
*Actions → Build & Release → Run workflow*.

The version in the APK name comes from `version:` in `pubspec.yaml`, so bump it
(`0.1.0+2`) together with the tag.

## Signing

Phase 1 ships with the default debug keystore so the pipeline works out of the
box. To sign with a real release keystore later:

1. Create a keystore locally (never commit it):
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA \
     -keysize 2048 -validity 10000 -alias upload
   ```
2. Base64-encode it and add it as the repository secret `ANDROID_KEYSTORE_BASE64`:
   ```bash
   base64 -w 0 upload-keystore.jks
   ```
3. Add these secrets as well: `ANDROID_KEYSTORE_PASSWORD`,
   `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.
4. Add a workflow step that decodes the secret into
   `android/app/upload-keystore.jks`, writes `android/key.properties`, and
   reference `key.properties` from `android/app/build.gradle` as documented by
   Flutter.

`*.jks`, `*.keystore` and `android/key.properties` are already in `.gitignore`.

## Configuration

Defaults live in `lib/core/constants/app_constants.dart`:

| Constant | Default |
| --- | --- |
| `defaultFocusDuration` | 25 min |
| `defaultShortBreakDuration` | 5 min |
| `defaultLongBreakDuration` | 15 min |
| `defaultSessionsBeforeLongBreak` | 4 |

User-editable settings are stored by the settings feature (Task 2) and override
these defaults at runtime.

## License

MIT — see the repository for details.
