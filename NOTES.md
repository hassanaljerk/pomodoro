# NOTES — decisions behind the redesign

Short, dated notes. `AGENTS.md` is the state; this file is the reasoning.

## 2026-12-08 — visual direction

**Teenage engineering, not "dashboard".** Flat surfaces, 1px hairlines, 4dp
corners, no shadows in the chrome, one chromatic colour per mode. The timer is
the only object allowed to be large; everything else is small and quiet. Cards
are replaced by hairline-separated rows, which also removes the nested-radius
problem on small screens.

**One accent at a time.** The accent is the current mode colour (focus coral,
short mint, long indigo) and everything that reads as "active" uses it: the nav
indicator, ticks, the filled button, the needle. Amber is reserved for overdue
and nothing else.

**Text on a filled button is chosen by luminance, not by theme.** The brief says
`#0F0E12` in dark and `#FFFFFF` in light, but white on `#E5513B` is ~3.9:1 and
fails the 4.5:1 rule. `ModeColors.onColor` picks the better of the two, so the
light Focus button gets dark text. Recorded as a deliberate deviation.

**Arabic has no negative tracking.** The Latin scale uses -0.4/-2.5; applying
that to a joined script makes the word look broken. `AppType` drops tracking
when the locale is Arabic.

## 2026-12-08 — architecture

**Tokens are an InheritedWidget, not `Theme.of`.** The accent changes with the
timer phase and must tween over 500ms without rebuilding `MaterialApp` (which
would restart the Navigator). `AnimatedAppTheme` lerps `AppTokens` and provides
`AppThemeScope`; an `AppAccent` `ThemeExtension` mirrors the accent for
Material's dialogs and text fields.

**The scope wraps the Navigator.** `MaterialApp.builder` is used instead of
wrapping `home`, otherwise a pushed Settings route would sit outside the scope
and crash on `context.tokens`.

**Settings is a full screen.** The old sheet had grown past a sheet: it needs
pickers, a scene gallery and a hidden developer section. The timer keeps a
sliders button that pushes it.

**Settings fields land in Task 1.** `PomodoroSettings` already carries language,
appearance, scene, skin, reduce motion, sound, haptics and keep-awake, so the
skeleton has real values to bind to and Tasks 2/24/25 only fill UI. The JSON
reader is additive: an old settings blob loads with defaults for the new keys.

**Fonts.** IBM Plex Sans Arabic (200/300/400/500) is the single voice for both
scripts — it carries Latin and Arabic — which avoids a Latin/Arabic weight
mismatch. Amiri is the serif display face (Paper skin, calligraphy scene); Reem
Kufi is the geometric display face (Neon, Block). All bundled, ~1.5 MB.

**No new state management.** Riverpod stays as is; the scene and debug settings
will be plain providers on top of `settingsProvider`.

## 2026-12-08 — performance rules for the scene work

- One ticker per scene view, one `RepaintBoundary`, no per-particle widgets.
- `p` is derived from timestamps and interpolated between the timer's 1-second
  snapshots; the engine is not polled at 60fps.
- Paints, paths and seeded layouts are built outside `paint()` and cached by
  `(seed, size)`.
- Glows are layered translucent circles or radial gradients — no `MaskFilter`
  blur in the hot path (the old ring used one; the dial replaces it).
- Auto quality: average tick delta over 12ms for 2s drops to the low tier.

## 2026-12-08 — Task 3 layout decisions

**The timer has no stepper.** Durations belong to Settings (one tap from the
sliders glyph), so the timer keeps exactly one filled control — Start — and the
dial gets the vertical space. A stepper beside the dial would have made two
things compete for the same glance.

**The nav is full-bleed, with the gesture inset inside it.** The bar's hairline
is the top edge of a 56dp strip that runs to the bottom of the screen; the
system gesture inset is padding inside the strip, not outside it, so the bar
never appears to float. The selected tab is marked by a 3dp indicator that
slides with `AnimatedAlign`, not by a capsule.

**The add form cycles instead of opening pickers.** Day is a three-segment
control (Today / Tomorrow / Someday); time and length are hairline chips that
step through fixed values on tap (08:00–20:00 in hourly slots, 15/25/45/60/90
minutes). No Material time picker, no extra rows, and the form stays one line
until it is tapped.

**Tab index moved to a provider** (`selectedTabProvider`) so the play button on
a task can send the user to the dial after the session starts.

**The task strip above the nav was dropped.** A second strip competed with the
dial, and the linked task already sits inside the dial face.

**Retired widgets.** `glass_text_field.dart`, `glass_panel.dart` and
`ring_progress.dart` are deleted — the redesign replaced all three with
token-based controls and no test referenced them.

**The dial's floor is 120dp.** `TickDial` is sized from the space left between
the segmented control and the task chip, so a short screen shrinks the dial
instead of overflowing the column.

## 2026-12-08 — Task 4 motion decisions

**Nothing animates forever.** The Start button breathes three times and then
stays still, and the tick sweep runs once per mount or reset. An endless loop
would keep the app from ever going quiet, would burn a frame budget for nothing,
and would make `pumpAndSettle` in a widget test hang. Every animation in the app
is now a one-shot that finishes.

**Stagger without timers.** Row delays are `Interval`s on a single tween
(`_Stagger`), not `Future.delayed`. A pending `Timer` outlives the widget and
fails widget tests at teardown; an `Interval` cannot.

**Reduced motion is read from the theme scope.** `AppThemeData.reduceMotion`
comes from the settings, so a widget calls `context.motion(duration)` instead of
reading `settingsProvider`; only the app root touches the setting.

**Tab switches animate the incoming tab only.** The stack stays an
`IndexedStack`, so scroll positions survive; a 250ms fade plus a 14dp nudge in
the direction of travel is enough to read as a change of place.

**Completion is a beat, not a ripple.** One 3.5% scale beat of the dial plus a
medium haptic and the system alert tone (both behind their settings). Feedback
is best-effort and wrapped: a missing platform channel must never take a
finished phase down with it.

## 2026-12-08 — scene engine decisions

**A scene is a pure paint function.** `Scene.paint(canvas, size, state, cache)`
and nothing else: no providers, no controllers, no clocks. Everything a scene
may know arrives in `SceneState` (progress, phase, tokens, quality, reduce
motion, seed). That is what lets 18 scenes be tested by painting them offscreen
at five progress values in two skins.

**The engine interpolates, the scene does not.** The timer only reports progress
once a second; `SceneView` keeps a `ValueNotifier` and walks it linearly between
snapshots on its own ticker, and the painter is subscribed to that notifier
through `CustomPainter.repaint`. A frame repaints a canvas and rebuilds no
widgets.

**One ticker, and only while it matters.** The ticker runs when the timer runs,
the app is resumed and motion is allowed; otherwise the scene holds a still
frame. Backgrounded means stopped, not slowed.

**Cached paints are part of the contract.** `SceneCache` survives between frames
and is cleared when the canvas size or the tokens change, so scenes can keep
paths, gradients and seeded layouts without leaking state across a skin change.

**Quality has two tiers and a budget.** High allows 150 particles, low 48. In
`auto`, the view feeds its own frame deltas to `SceneQualityController`, which
steps down after ~1.5s of frames over 22ms. A forced tier ignores the meter.

**Unknown scene ids fall back, they do not break.** A stored id with no scene
draws `PlaceholderScene` (a disc sinking to a hairline horizon), so an old
setting or a scene added later never leaves a blank screen. `none` and `random`
are reserved ids, not scenes, and are not in the picker.

**Developer tools are five taps on the version.** Quality override, a progress
scrubber and a finale button; they write through the normal settings and a
debug-only provider, so nothing in the app has a second code path.

## 2026-12-08 — Task 24: persistence and reset

**A snapshot holds an instant, not a countdown.** `TimerSnapshot` stores
`runStartedAt` and `accumulated`; the remaining time is always recomputed. That
is why a phase that ended while the process was dead is finished and logged once
at launch instead of being lost, and why no write is needed per tick — the
snapshot is written on transitions only.

**The ongoing notification is a chronometer, not a repeating update.** Android
renders `usesChronometer` itself from a `when` timestamp, so the countdown keeps
running with the process asleep and there is no background service and no polling
to keep it honest. It is silent (low importance, no sound, no vibration) and uses
its own channel, so it never fights the phase-end alert.

**Reset keeps the language.** "Reset all data" deletes tasks, sessions and the
timer snapshot, clears both notifications, resets the timer and returns settings
to defaults — but the language survives, because someone reading Arabic should
not be dropped back into English by clearing their data.

## 2026-12-08 — Task 25: the five skins

**A skin is shape, not just colour.** Industrial (4dp, Plex), Paper (2dp,
Amiri), Glass (18dp, gradient page), Neon (6dp, Reem Kufi, one glow) and Block
(4dp, 3dp border, hard 4dp shadow, Reem Kufi). Because radius and border width
are tokens, the picker can draw each row in its own skin with the same widgets
the app uses — no screenshots, no drift.

**Skins tween at 400ms, modes at 500ms.** `AnimatedAppTheme` looks at whether
the skin changed and picks `AppMotion.skin` or `AppMotion.accent`. A mode change
is a colour story and can drift; a skin change is a shape story and should land.

**Scenes follow the tokens, they are not restyled.** A scene reads accent, ink
and background from the live tokens, so it changes with the skin automatically
and keeps its own composition — the test paints every scene in all five skins
and both brightnesses.
## 2026-12-08 — Task 26: QA and polish

**The layout matrix is a test, not a checklist.** `test/features/shell/layout_test.dart`
pumps the whole app at 360x640 and 430x932, text scale 1.0 and 1.3, English and
Arabic, dark and light, then walks all three tabs plus Settings and drags the
settings list to the bottom. Any overflow fails the test with the combination in
the reason string. It is 16 tests and it is the only way this repo can catch a
layout bug without a device.

**Dead code went.** `app_colors.dart` and `app_text_styles.dart` predated the
token system; only `AppColors.textPrimary` was still reachable, as `AppIcon`'s
default colour. `AppIcon.color` is now required and both files are gone. The
palette assertions moved to `AppTokens.base(industrial, …)` in
`design_tokens_test.dart`.

**Frame budget fixes are small and specific.** The firefly swarm was allocating
two `Paint`s per fly per frame and the tide one per foam dash; both now reuse a
paint declared outside the loop. Per-frame gradient shaders are kept to three or
fewer per scene (aurora bands, rocket plume, eclipse corona). Real frame times
still need a device; the auto quality controller is the safety net.

**Release 0.3.0:** arm64 18.4 MB, arm32 16.3 MB, up ~1 MB per APK from 0.2.0 —
the two display fonts (Amiri, Reem Kufi) and the scene code. Still no images and
no network code, so the growth is all local.
## 2026-12-08 — open items

- On-device checks from Phase 1 (notification, install) are still manual.
- `flutter analyze`/`test` only run in CI; every task's "verified" means a green
  CI run, not a local run.
