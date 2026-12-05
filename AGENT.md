# AGENT.md — working state for this repository

Read this first when resuming. It records what exists, what is decided, what is
forbidden, and what to do next. `TASKS.md` is the ordered plan; this file is the
context that the plan does not carry.

Last updated: 2026-12-05 (v0.1.1 released)

---

## 1. Current state

| Item | State |
| --- | --- |
| Stack | Flutter 3.50 (stable), Dart 3.4+, **no Material / no Cupertino**, Riverpod |
| App code | Custom UI shell: timer tab with a working local countdown, tasks tab (in-memory), activity placeholder. No storage, no notifications yet |
| Repository | https://github.com/hassanaljerk/pomodoro (public) |
| Latest release | `v0.1.1` — `pomodoro-v0.1.1-arm64.apk` (15.1 MB), `-arm32.apk` (12.6 MB) |
| Signing | Release-signed, certificate `CN=Pomodoro`, valid until 2054 |
| CI | Green. `analyze` → `test` → `build apk --release --split-per-abi` → release |
| Next task | **Task 2 — settings and core models** (see `TASKS.md`) |

Done: Task 1 (Flutter migration), Task 10 (Android config), Task 12 (workflow),
Task 13 (docs), Task 14 (first release), Task 16 (signing + shrinking),
Task 17 (signed splits), Task 18 (custom design system).
Open: Tasks 2–9, 11, 15.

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
7. **No Material, no Cupertino, no pre-built components.** No `Scaffold`,
   `AppBar`, `Card`, `ElevatedButton`, `TextButton`, `FloatingActionButton`,
   `SnackBar`, `ThemeData`, `Colors` or `Icons`. Build from `Container`, `Row`,
   `Column`, `Stack`, `CustomPaint`, `GestureDetector`, `AnimatedContainer`,
   `SafeArea`. `grep -rn "flutter/material.dart" lib` must stay empty.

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
| `flutter analyze` fails on `deprecated_member_use` | Flutter 3.50 deprecates `package:flutter/material.dart` | analyzer override; real fix is Task 15 |
| APK 42 MB | one universal APK | `--split-per-abi`, two assets |

## 6. Releasing

```bash
# bump version: pubspec.yaml `version:` and AppConstants.appVersion
git tag v0.2.0 && git push origin v0.2.0
```

Tag pushes publish; `workflow_dispatch` only produces an artifact. The APK names
come from `pubspec.yaml`, so bump both places or the release name and the file
name disagree.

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

## 8. How to resume

1. Read `TASKS.md`, find the first unchecked task.
2. Read the relevant feature folder under `lib/features/`.
3. Implement the task only, run what can be run locally (nothing Dart-specific),
   then push and let CI verify.
4. Tick the box, note anything surprising here, commit with a conventional message.
