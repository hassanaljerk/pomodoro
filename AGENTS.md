# AGENTS.md — working state for this repository

Read this first when resuming. `TASKS.md` is the ordered plan; this file is the
context the plan does not carry. If the two disagree, trust this file for facts
and `TASKS.md` for what to do next, then the git log.

Last updated: 2026-12-10 (QIMMAH 0.4.0 on branch `qimmah`; the FocusFlow design
adoption is merged, CI is green (149 app tests + 15 effect tests) and `v0.4.0` is
published with its split APKs)

---

## 1. Current state

| Item | State |
| --- | --- |
| Stack | Flutter 3.50 (stable), Dart 3.4+, Material **for behaviour only**, Riverpod 2, sqflite, shared_preferences, flutter_local_notifications |
| App code | QIMMAH: timer driven by a pure `TimerEngine` + `TimerController`, tasks in SQLite, spaced-repetition reviews, activity log with per-day stats, phase-end notifications |
| Repository | https://github.com/hassanaljerk/pomodoro (public); work branch `qimmah` |
| Latest release | `v0.4.0` (published 2026-12-10 from tag build `48482529812`, commit `58f7ef0`), the FocusFlow design adoption. `v0.3.0` was the QIMMAH merge |
| CI | `analyze` → `test` → `build apk --release --split-per-abi` → release on tag; a second job `visual-effects` analyzes and paints the isolated scenes |
| Design | FocusFlow (the `hassanaljerk/focusflow` repo), adopted for 0.4.0: lavender gradient page, white 22dp cards with a violet bloom, `#5B3FD9 → #8A6CF5` gradient actions, pale segmented track, floating bottom bar, 250dp ring; dark + light, English + Arabic RTL, five skins |
| Next step | The on-device pass (notification permission + arrival, ongoing countdown, motion at 60 Hz). The release `v0.4.0` is published from this commit; nothing else is open. |

Redesign progress: Task 1 (tokens, theme scope, settings skeleton, fonts) and
Task 2 (English/Arabic, RTL, 128 ARB keys, generated localisations, RTL test at
360x640) are done; CI runs `47987049215` and `47989062680` are green.

Task 3 replaced all three screens. The timer is a 60-tick dial (`TickDial`) with
a needle, a pulsing next tick, thin split numerals and a breathing colon; the
mode is a three-segment control and the cycle is four squares plus "Session N of
M". Tasks became Today / Week / Overdue slices with an inline add form that
cycles day, time and length, hairline rows, a drawn check tick and a play button
that starts the session and jumps to the dial. Activity leads with today's
minutes, three hairline cells (all-time sessions, best day, streak), a 7-day bar
chart with a dashed record line, then the per-day log. The bottom bar is now a
full-bleed hairline strip with a sliding 3dp indicator. Tasks gained
`scheduled_at` and `duration_minutes` (schema v2, two additive ALTERs, migration
test in `test/core/database_test.dart`). `glass_text_field.dart`,
`glass_panel.dart` and `ring_progress.dart` were deleted. Task 3 is green at
CI run `48006471262` (79 tests).

Task 4 added the motion layer. `TickDial` sweeps its sixty ticks in on mount and
after a reset, and beats once per completed phase; `AppButton` can breathe
(three cycles, then still); the tab switch cross-fades the incoming tab; the nav
indicator springs; task rows stagger in and their strike-through fades; activity
bars grow and the numbers count up. Reduced motion comes from
`AppThemeData.reduceMotion` (`context.motion(duration)`), so no screen reads the
settings provider for it. Phase completion plays a medium haptic and the system
alert tone behind the sound/haptics settings, best-effort with a caught error.
Nothing animates forever, and no animation uses a `Timer`. Task 4 is green at
CI run `48007759755` (79 tests, no new tests: motion is visual).

Task 5 added the scene engine in `lib/features/scenes/`. A scene is a pure
`paint(canvas, size, state, cache)`; `SceneState` carries progress, phase,
tokens, quality, reduce motion and a seed, so scenes never touch a provider.
`SceneView` owns one ticker and one `RepaintBoundary`, interpolates the timer's
one-second progress through a `ValueNotifier` wired to `CustomPainter.repaint`,
stops when backgrounded or paused, and cross-fades between scenes.
`SceneCache` is cleared on size or token changes. `SceneQualityController`
drops from high to low after sustained slow frames unless a tier is forced.
`SceneRegistry.all` is still empty: Tasks 6–23 append one scene each, and an
unknown or unregistered id draws `PlaceholderScene`. The scene shows only on the
timer tab; tasks, activity and settings keep the skin background. The picker
lives in Settings (live thumbnails, None, Random-per-day); five taps on the
version reveal quality, a progress scrubber and a finale button.
`PomodoroSettings.sceneQuality` was added (persisted, tolerant reader). Task 5
is green at CI run `48009422579` (90 tests).

Task 6 added the first real scene, `MeltingIceScene` (`melting_ice`), and the
scene test now paints every registered scene at five progresses, both phases,
five skins and two brightnesses — so Tasks 7–23 only need the scene and its
registry line. Scenes stage their subject in the lower half: the dial owns the
centre of the screen. Task 7 added `SunJourneyScene` (`sun_journey`) and
turned the scrim into a vignette, so scenes can be vivid at the edges and calm
behind the dial. Task 7 is green at CI run `48011184666`. Task 8 added `BurningCandleScene`
(`burning_candle`) and is green at `48012088248`; Task 9 added `GrowingPlantScene`
(`growing_plant`) and is green at `48013150493`; Task 10 added `RisingTideScene`
(`rising_tide`) and is green at `48014096629`; Task 11 added `MoonNightScene`
(`moon_night`, seeded stars, crescent moon, hills, finale shooting star) and is
green at `48014778670`; Task 12 added `RainClearingScene` (`rain_clearing`,
drops thinning with progress, warm break, puddles, finale ring) and is green
at `48015912585`; Task 13 added `HourglassScene` (`hourglass`, clipped drain,
cone pile, thread, hairline frame) and is green at `48017028182`; Task 14 added `SnowyVillageScene`
(`snowy_village`, hill with five seeded houses, lit windows, smoke, drifting
snow) and is green at `48018190106`; Task 15 added `CoolingCoffeeScene`
(`cooling_coffee`, top-down cup, steam thinning with progress) and is green
at `48019108647`; Task 16 added `RocketLaunchScene` (`rocket_launch`,
pad and tower fixed, rocket climbing, flickering plume) and is green at
`48019942453`; Task 17 added `MountainHikeScene` (`mountain_hike`, switchback
trail walked by arc length, summit flag) and is green at `48023956812`;
Task 18 added `FirefliesJarScene` (`fireflies_jar`, seeded swarm in a jar)
and is green at `48025512389` (first run failed on `drawCircle` being handed a
`Color` instead of a `Paint`). Task 19 added `CalligraphyScene`
(`calligraphy`, tapered ribbon written along a cubic spine) and is green at
`48027164471` (first run failed: `PathMetrics` is not re-exported by
`flutter/widgets`). Task 20 added `SolarEclipseScene` (`solar_eclipse`, the
moon crosses the sun and totality lands at the end) and is green at
`48028152161`; Task 21 added `TrainJourneyScene` (`train_journey`, the train
holds the frame while the country scrolls) and is green at `48029796672`;
Task 22 added `AuroraScene` (`aurora`, three drifting sine bands whose hues are
rotated from the accent) and is green at `48030709521`; that run first
failed in the APK step with `Error resolving plugin
dev.flutter.flutter-plugin-loader` (runner network flake) — analyze and test
had passed, and `gh run rerun --failed` went green without a code change. Task 23
added `FillingGlassScene` (`filling_glass`, clipped fill with bubbles and a
measure scale) and is green at `48035616566` — the last of the eighteen scenes.
Eighteen scenes are registered: melting ice, sun journey, burning candle,
growing plant, rising tide, moon night, rain clearing, hourglass, snowy village,
cooling coffee, rocket launch, mountain hike, fireflies in a jar, calligraphy,
solar eclipse, train journey, aurora, filling glass.

Task 24 made the timer survive the process. `TimerSnapshot` is pure data with a
tolerant JSON reader; `PrefsTimerSnapshotStore` keeps it under
`pomodoro.timer.v1`; `TimerEngine.snapshot()/restore()` move the engine in and
out. `TimerController` writes a snapshot on every transition (never per tick,
because the remaining time is derived from the stored instant) and restores it
in `build()`: if the end timestamp passed while the app was dead, the phase is
finished and logged exactly once at launch. The ongoing notification is a silent
`usesChronometer` countdown with the end instant baked in, so Android keeps
counting with the process asleep; it appears on start and is cancelled on pause,
reset, skip and phase change. Settings gained a Data section — "Reset all data"
asks first, then deletes tasks and sessions, forgets the snapshot, clears the
shade, resets the timer and returns the settings to defaults, keeping the chosen
language. `deleteAll()` was added to both repositories. Task 24 is green at
`48037311804` (109 tests).

Task 25 put the five skins in reach. They already existed as token sets
(radius 4/2/18/6/4, Block alone with a 3dp border and a hard shadow, Paper in
Amiri, Neon and Block in Reem Kufi, Glass and Neon with a gradient page); what
was missing was a way to pick one. `skin_picker_sheet.dart` lists the five in
their own tokens — each row is a live swatch plus the name set in that skin's
heading face — and writes through `setSkin`. `AppMotion.skin` (400ms) is used
by `AnimatedAppTheme` when only the skin changed, so a skin switch lands faster
than a mode change. Settings now sits on `AppBackground`, so the Glass blobs and
the Neon glow show there too. `test/core/skins_test.dart` pins the radii, the
border and shadow, the heading faces, and a 7:1 ink / 4.5:1 muted contrast floor
for all ten skin-brightness pairs. Task 25 is green at `48038823963` (118
tests).

Task 26 was the QA pass, and it earned its keep: the new layout matrix
(`test/features/shell/layout_test.dart`, 16 combinations of 2 sizes × 2 text
scales × EN/AR × dark/light) found two real bugs. Activity overflowed by 29px at
1.3 text on 360x640 — it was a Column with an Expanded list, so the header block
alone could exceed the page; it is now a `CustomScrollView` with the header in a
sliver list and the days in a sliver list. Settings overflowed by 8.7px in
Arabic because the title in its header Row had no width bound; it ellipsizes now.
The test installs its own `FlutterError.onError` and dumps the full diagnostic,
so a future failure names the widget and line. Dead code went too:
`app_colors.dart` and `app_text_styles.dart` are deleted and `AppIcon.color` is
required. Per-frame `Paint` allocations were hoisted out of the firefly and tide
loops. Version is 0.3.0+4; the release build is arm64 18.4 MB and arm32 16.3 MB.
Task 26 is green at `48042828780` (135 tests).

Gotcha paid for: `intl` exports its own `TextDirection`, which shadows the
`dart:ui` one; hide it (`hide TextDirection`) before using `.ltr`. And
`resolveLocale` must not touch `WidgetsBinding` (unit tests have no binding) —
it reads `PlatformDispatcher.instance.locale`.

Phase 1 (the first 20 tasks, archived in `TASKS.md`) delivered: Flutter
migration, settings + sheet, SQLite storage, timer engine and controller,
tasks, activity log, notifications, Android config, signing, split APKs, CI
release pipeline, docs, and a custom design system. Two checks remain manual
because there is no device: the notification permission/arrival and installing
the APK. Phase 1 ended at `v0.2.0`.

## 2. Hard rules

1. **Never change the release keystore password.** The owner set it and wants it
   kept. Do not propose rotating it; do not re-encrypt the keystore.
2. **Never commit key material.** `*.jks`, `*.p12`, `*.pem`, `key.properties` are
   gitignored; the keystore lives outside the repo at `../keys/`.
3. **One task at a time.** Implement, verify, tick `TASKS.md`, update this file,
   commit. Never batch tasks.
4. **Business logic stays out of widgets.** `domain/` and `data/` must not import
   `flutter/material.dart`.
5. **No build-time code generation.** No `build_runner`, no Drift. Localisation
   Dart is produced by `tool/gen_l10n.mjs` from the ARB files and committed.
6. **Never claim something is verified when it was not.** There is no Flutter SDK
   in Termux. `flutter analyze` / `flutter test` run only in CI. Say "CI is the
   compile check", not "it works".
7. **Material for behaviour, not looks.** Allowed: `MaterialApp`,
   `showModalBottomSheet`, `AlertDialog`, `TextField`, `MaterialLocalizations`.
   Forbidden: `Scaffold`, `AppBar`, `Card`, `ElevatedButton`, `TextButton`,
   `FloatingActionButton`, `SnackBar`, `Switch`, `NavigationBar`, `Dismissible`,
   `Icons`, Material colours and elevation. Every Material surface is restyled
   from the tokens (`elevation: 0`, hairline border, our radius and type).
8. **Scenes are drawn, not shipped.** No image files for backgrounds; all 18
   scenes are `CustomPainter`s. Fonts are bundled; nothing loads at runtime.

## 3. Environment facts (Termux on Android)

- No Flutter, no Dart, no Java, no Gradle locally. `pkg install openjdk-17`
  stalled and was abandoned. Node 22 and curl are available.
- `android/` is **not committed**. CI generates it with
  `flutter create --platforms=android` then runs `node tool/configure_android.mjs`
  (label, permissions, signing, minify/shrink, ProGuard, Maven mirror,
  desugaring).
- Gradle changes go in that script, never in a checked-in `build.gradle`.
- The APK reports `minSdkVersion 24`, `targetSdkVersion 36`, `compileSdk 36`,
  v2-only signing. Read these from the APK with `aapt2 dump badging`, never from
  a doc.
- GitHub CLI is authenticated as `hassanaljerk` with `repo` + `workflow` scopes.

## 4. Signing

- Keystore: `../keys/pomodoro-upload.p12` (PKCS12, alias `upload`, `CN=Pomodoro`,
  RSA 2048, expires 2054), created with `openssl`.
- Secrets: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
  `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`. Without them the build falls back
  to the debug key so forks still build.
- CI verifies with `apksigner` and logs the DN.

## 5. CI pitfalls already paid for

| Symptom | Cause | Fix in place |
| --- | --- | --- |
| `Unresolved reference 'util'` | Gradle Kotlin DSL binds `java` to the plugin extension | top-level `import java.util.Properties` |
| `HTTP 429` from Maven Central | shared runner IPs | Google mirror prepended |
| `Not a signed jar file` | `keytool -printcert -jarfile` cannot read v2/v3 | `apksigner verify --print-certs` |
| `deprecated_member_use` on `flutter/material.dart` | Flutter 3.50 import rename | per-file `// ignore_for_file: deprecated_member_use`; the durable fix is the `material_ui` rename (deferred) |
| `pageRouteBuilder` isn't defined | it is on `WidgetsApp`, not `MaterialApp` | use the default `MaterialPageRoute` |
| `aapt2` reports `minSdkVersion:'24'` | the key is not `sdkVersion` | parse `minSdkVersion`, with a fallback to `aapt` |
| APK 42 MB | one universal APK | `--split-per-abi` |

## 6. Releasing

```bash
# bump pubspec.yaml `version:` and AppConstants.appVersion
git tag v0.3.0 && git push origin v0.3.0
```

Tag pushes publish; `workflow_dispatch` only produces an artifact. The release
body is `.github/release-notes.md` rendered with `{{VERSION}}` and
`{{MIN_ANDROID}}`; `SHA256SUMS.txt` is published next to the APKs.

## 7. Design system (before the redesign)

`docs/design.md` was the Phase 1 brief: dark only, 8pt scale, indigo accent,
pills, glass panels. The redesign replaces the *look* (4dp radius, hairlines,
per-mode accent, light theme, skins) but keeps the principles: one accent, one
filled control per screen, no shadows (except the Block skin), hierarchy by
opacity, motion only on action or state change.

## 8. Data and state

```
lib/core/database/app_database.dart    schema v3 (tasks, sessions, reviews), FK on
lib/core/database/database_providers   appDatabase / task / session / review repositories
lib/core/clock.dart                    clockProvider — the only place DateTime.now is read
lib/core/notifications/                NotificationService + Local/Noop
lib/features/<feature>/{domain,data,application,presentation}
```

- Riverpod 2 without codegen: `Notifier` for settings and the timer,
  `AsyncNotifier` for tasks, activity and reviews.
- `TimerEngine` takes `now` on every call and never reads the clock; the
  controller is the only place that does (`clockProvider`).
- Widget tests override the repository and notification providers with the fakes
  in `test/support/fake_repositories.dart`; database tests use
  `sqflite_common_ffi` against a temp file.
- A skipped phase is `completed: false` and is never written to the log, and a
  skipped review never advances its stage.
- Task schema v2 adds `scheduled_at` and `duration_minutes`; schema v3 adds
  `sessions.is_review`, `sessions.review_stage` and the `reviews` table
  (`UNIQUE(task_id)`, `completed_count`, `next_due_at`, `mastered`). Both
  migrations are additive and covered in `test/core/database_test.dart`.

## 9. The 26-task redesign (complete, v0.3.0)

Decisions already taken (details in `NOTES.md`):

- Tokens live in `lib/core/design/app_tokens.dart` and are provided by an
  `InheritedWidget` (`AppTheme`), not by `Theme.of`, so the accent can tween
  per mode without rebuilding `MaterialApp`. An `AppAccent` `ThemeExtension`
  mirrors the accent for Material's own widgets.
- Localisation: ARB files are the source; `tool/gen_l10n.mjs` emits the Dart
  (including ICU plurals) and the output is committed, so `analyze` works in CI
  without a generation step.
- Fonts bundled in `assets/fonts/`: IBM Plex Sans Arabic 200/300/400/500 (also
  supplies the Latin face), Amiri (Paper skin + calligraphy), Reem Kufi
  (Neon/Block headings).
- Skins change tokens, radii, fonts and background treatment only; layout is
  identical. Scenes keep their own palettes in every skin.
- Settings is a full screen pushed from the sliders icon; the timer settings
  sheet is retired. `PomodoroSettings` grows language, theme, scene, skin,
  reduce-motion, sound, haptics, keep-awake; the JSON reader stays tolerant.
- The scene engine computes `p` from timestamps and interpolates between the
  timer's 1-second snapshots, so a 25-minute phase moves at 60fps and survives
  pause/restart. **Superseded in 0.4.0:** the scenes and that engine now live in
  `visual_effects/` (section 10) and are no longer part of the app.

## 10. QIMMAH merge — 0.4.0 (branch `qimmah`)

The owner asked for one app, **QIMMAH (قمة)**, built from two existing projects:
`~/focusflow_ui` supplied the interface and stayed the working tree;
`~/777/pomodoro` supplied the working logic (timer, tasks, sessions, database,
history) and was copied over it. The FocusFlow originals are preserved under
`design_source/focusflow/` and excluded from analysis.

**Four tabs.** Home (timer), Tasks, Review, History. `PillNav` keys are
`nav-home`, `nav-tasks`, `nav-review`, `nav-history`; the Review tab carries a
warning dot when reviews are due.

**Spaced repetition.** `lib/features/review/` is new:
`ReviewSchedule` (pure: 1, 3, 7, 14, 30 days; mastery at five), `ReviewItem`
(one row per task), `ReviewRepository` + `SqfliteReviewRepository`, and
`ReviewsController` joining rows with tasks and focus seconds. Completing a task
enrolls it (`tasks_controller.dart`), idempotently; `UNIQUE(task_id)` plus
`ConflictAlgorithm.ignore` is what makes that true. The review is never a second
task: it is a row linked to the original.

**Review timer.** `TimerEngine.setReviewPhase` turns the current phase into a
focus phase with its own length, a task and a stage; `CompletedPhase` carries
`isReview`/`reviewStage`; `updateSettings` refuses to resize a running review;
`selectTask` leaves review mode. `TimerController.startReview` clamps 5–180
minutes. Only a phase that reaches zero calls `ReviewRepository.complete` (a
transaction); skip and reset never advance the stage. Review sessions are logged
with `is_review` and excluded from `focusSecondsByTask` and focus totals.

**Smart length.** 30% of the original study time, floored to whole minutes, min
5. `ReviewEntry` carries `suggestedMinutes` and `originalMinutes`, so the sheet
says what the suggestion came from instead of re-deriving it.

**Branding.** The official master is `branding/original/qimmah_logo_1080.png`
(1080×1080, read-only, never redrawn or recut). `tool/branding/generate_branding.mjs`
decodes/encodes PNG with Node `zlib` (no ImageMagick or PIL in Termux) and
writes launcher icons, the 432 px adaptive foreground at 60 % (inside the
66 % mask safe zone), the 512 px splash at 70 %, the 512 px store icon at 88 %
and `branding/android/res/**`. `tool/configure_android.mjs` copies that `res/`,
uses `@string/app_name` (Arabic/English) and adds `roundIcon`. The workflow
regenerates branding before creating the Android project. Package name
(`com.aljerk.pomodoro`) and signing key are unchanged on purpose. **The one
image the app ships** is the generated splash copy, drawn as a 48 dp rounded
tile in the Settings About block (`about-logo`); everything else on screen is
drawn code. `promt.md` (in `/sdcard/Download/focusflow_ui/`) called for the
launcher, adaptive icon, splash and About page; there is no login or
registration screen; the home header carries the mark as a 30 dp tile beside
the name.

**Scenes isolated.** The 18 `CustomPainter` scenes plus the placeholder moved to
`visual_effects/`, a standalone package (`qimmah_visual_effects`) with its own
`SceneTokens`, `ScenePhase`, `SceneLabels` and `SceneStage`. The app no longer
imports them, `lib/features/scenes/` and its test are deleted, and
`PomodoroSettings` lost `sceneId`/`sceneQuality` along with the picker and the
developer panel. The package is excluded from the app's analysis and has its own
CI job. Every scene is documented in
`visual_effects/documentation/effects/` (generated by
`visual_effects/tool/generate_effect_docs.mjs`); the inventory is
`documentation/inventory.md`.

**Design.** The owner named the `focusflow` repository itself as the design
source, so the presentation layer follows it rather than the earlier
`focusflow_ui` redesign. The light page is its two-stop lavender wash
(`#E6E0FA → #F6F3FF`), cards are white with 22dp corners and a violet bloom
(8 %, blur 18, y 6), the primary action is a `#5B3FD9 → #8A6CF5` gradient pill,
the segmented control is a pale track with one accent pill, the bottom bar
floats (margin 14, radius 28), the timer is the 250dp ring with 58/800 numerals,
and every tab opens with the 28/800 FocusFlow page header.
`lib/core/design/focusflow.dart` holds the palette and the token helpers;
`lib/core/widgets/focusflow.dart` holds `FfCard`, `FfHeader`, `FfCircleIcon`,
`FfBadge`, `FfCheckDot`, `FfPill`, `FfRing`, `FfGhostButton`, `FfStat` and the
drawn calendar-and-clock illustration. Icons stay drawn code: `AppIcon` grew
`menu`, `search`, `send`, `calendar`, `info`, `bolt`, `clock`, `trophy`, `home`
and `drag`, so hard rule 7 is intact. The `industrial` skin resolves to the
FocusFlow values exactly (`#5B3FD9` / `#8A6CF5` / `#EDE8FF` / `#1E1A3C` /
`#7B7797`); the other skins keep their own palettes on the same shapes. Dark
mode is the same design derived: deep violet page, raised `#14123A` surfaces,
hairline edges because a violet shadow would only read as noise. The old tick
dial and the square ghost button were deleted. Tests: the skip control now sits
below the fold, so `app_test` scrolls the home list; `design_tokens_test` pins
the new accents; the Arabic layout test checks the stat-card labels.

**Version.** `pubspec.yaml` 0.4.0+5, `AppConstants.appVersion` 0.4.0,
`databaseVersion` 3, ARB 166 keys regenerated with `tool/gen_l10n.mjs`.

**CI.** Run `48479263609` is green with the FocusFlow design: `analyze`, 149 app
tests, both split APKs (arm64 19.7 MB, arm32 17.4 MB) and the `visual-effects`
job (15 tests). The merge before it was green at `48408163509`; the cleanup
pass there renamed the History tab and screen to `history`, judged "overdue" at
day boundaries and covered the review screen in Arabic at 1.3 text.

**Not verified here:** no Flutter/Dart in Termux. `analyze`, `test` and the APK
build happen only in CI; the on-device notification and motion checks are still
open.

**Known gaps (prompt audit, 2026-12-10).** Nothing here fails CI.

- `promt.md` (the master brief at `/sdcard/Download/focusflow_ui/promt.md`) is
  cut mid-Part 11 ("Do not duplicate the entire timer implementation
  unnecess"). Anything after Part 11 is unknown; everything written through
  Part 11 has a matching implementation in this repository.
- Logo: launcher, adaptive + round icon, splash, the Settings About mark and
  the 30 dp tile beside the name on the home header all come from the generated
  copy. This app has no login or registration screen; the master PNG is never
  modified.
- No device has run 0.4.0 yet; notification permission/arrival and motion at
  60 Hz are the open checks.
- `timer_controller_test` prints "phase feedback unavailable" because the unit
  test has no binding; `_playFeedback` catches it on purpose.
- The `material_ui` import rename is deferred; affected files carry
  `ignore_for_file: deprecated_member_use`.

## 11. How to resume

1. Read `TASKS.md`, find the first unchecked item.
2. Read this file's sections 9–10 and `NOTES.md` for decisions.
3. Implement only that task, run what can run locally (nothing Dart-specific),
   push, let CI verify, fix, then tick and commit.
