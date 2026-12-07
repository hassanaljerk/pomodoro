# Design system — Pomodoro

Binding visual brief. Read before touching a screen.

## The hard rule

**Material is used for behaviour, never for looks.** `MaterialApp`,
`showModalBottomSheet`, `AlertDialog` and `TextField` are in because they carry
localisations, focus traps, the keyboard inset and IME behaviour that are not
worth rebuilding. They are always re-skinned from the tokens: transparent sheet
backgrounds, `elevation: 0`, `surfaceRaised` fills, hairline borders, our type
scale, and `Pressable` instead of Material's buttons.

Still forbidden: `Scaffold`, `AppBar`, `Card`, `ElevatedButton`, `TextButton`,
`FloatingActionButton`, `SnackBar`, `Switch`, `NavigationBar`, `Dismissible`,
`Icons`, and any Material colour or elevation. Screens are built from
`Container`, `Row`, `Column`, `Stack`, `CustomPaint`, `GestureDetector`,
`AnimatedContainer` and `SafeArea`.

Icons are painted from paths (`core/widgets/app_icon.dart`); nothing depends on
the Material icon font, even though `uses-material-design` is now on.

## Brief

- **Product:** a Pomodoro timer used in short bursts, often one-handed, often in
  low light.
- **Job:** show the remaining time from arm's length, make the next action
  obvious, stay out of the way otherwise.
- **Constraint:** dark-only. A timer that flashes a white screen at 23:00 is a
  failed timer.

## Concept: an instrument in a dark room

One deep field, one raised surface, one accent. The screen reads like a piece of
hardware: a thin arc, a numeral, four dots. Nothing is boxed that does not need a
box.

## Tokens

### Colour (`core/design/app_colors.dart`)

| Token | Value | Use |
| --- | --- | --- |
| `background` | `#0F1115` | Page field |
| `surface` | `#181B22` | Panels, inputs, ghost buttons |
| `surfaceRaised` | `#1F232C` | Pressed / nested |
| `border` | `rgba(255,255,255,0.08)` | Every hairline |
| `borderStrong` | `rgba(255,255,255,0.15)` | Focus rings, inactive ticks |
| `accent` | `#6366F1` | State and the single primary action |
| `accentMuted` | `rgba(99,102,241,0.18)` | Selection fill, glow |
| `textPrimary` | `white @ 92%` | The numeral, task titles |
| `textSecondary` | `white @ 62%` | Body |
| `textTertiary` | `white @ 44%` | Labels, phase name |
| `textDisabled` | `white @ 30%` | Hints, empty-state glyphs |

Two extra colours exist and are never decorative: `danger` and `success`.

### Spacing (`core/design/app_spacing.dart`)

Strict 8pt scale: `8, 16, 24, 32, 40, 48, 64`. A `4` half-step exists only for
optical nudges inside dense rows. Radii: 12 (small), 20 (panels, inputs), 28,
and a pill radius for buttons and nav.

### Type (`core/design/app_text_styles.dart`)

One family (platform sans). Hierarchy is size + weight + opacity, never rules or
boxes.

| Role | Size / weight | Opacity |
| --- | --- | --- |
| display (timer) | 72 / 200, tracking -2.4 | 92% |
| title | 22 / 600 | 92% |
| body | 15 / 400 | 62% |
| label | 13 / 500 | 62% |
| caption | 12 / 400 | 44% |
| overline (screen name) | 12 / 600, tracking 0.6 | 44% |

## Layout

```
┌──────────────────────────────────┐
│ Pomodoro                  ● ● ○ ○│   overline + cycle dots
│                                  │
│             ╭────╮               │
│            │ 25:00 │             │   252px arc, 3px stroke, glow
│            │ Focus │             │
│             ╰────╯               │
│                                  │
│      ( ↺ )   [ Start ]   ( ⏭ )    │   ghost circles + accent pill
│                                  │
│  ╭────────────────────────────╮  │
│  │  ⏱ Timer   ▤ Tasks   ▥ Activity │  floating pill nav
│  ╰────────────────────────────╯  │
└──────────────────────────────────┘
```

## Components (`core/widgets/`)

| Component | What it is |
| --- | --- |
| `Pressable` | `GestureDetector` + `AnimatedScale`/`AnimatedOpacity`. All feedback is scale and opacity — no ripple, no splash. |
| `GlassPanel` | Translucent gradient + 1px hairline. No shadow, no elevation. |
| `AppButton` | Filled accent pill, the only filled control on screen. |
| `GhostIconButton` | 56px hairline circle for secondary actions. |
| `PillNav` | Floating pill with one animated selection capsule. |
| `GlassTextField` | A real `TextField` with `glassInputDecoration`: `surface` fill, hairline border, accent focus, our type scale. |
| `RingProgress` | `CustomPaint` arc with a blurred glow stroke. |
| `AppIcon` | Path glyphs in a 24×24 space. |

## Motion

- Press feedback: 120 ms, scale 0.96, opacity 0.82.
- Focus border: the `InputDecorator` transition (200 ms), border colour only.
- Nav selection: 220 ms `easeOutCubic`.
- Cycle dots: 260 ms.

No entrance animations, no parallax, no decorative looping. Motion only answers
an action or reports a state change.

## Review against the generic defaults

- *Cream + serif + terracotta* → not applicable: dark-only, no serif.
- *Near-black `#000` + acid green* → background is `#0F1115`, not black; accent is
  indigo `#6366F1`, used for state only.
- *SaaS cards with identical radius and grey shadow* → one panel style, no
  shadows, hierarchy from type.
- *All-caps eyebrows* → the screen name is sentence case at 44% opacity.
- *Fade-and-slide on every element* → only press, focus and state transitions.

## Accessibility floor

- Body and numeral text sit at ≥ 62% white on `#0F1115`, comfortably above 7:1.
- Every icon-only control carries a `Semantics` label (`Reset session`,
  `Skip to next phase`).
- Tap targets: 56px circles, 48px+ nav items, 52px primary button.
- The timer is never the only signal: phase name and cycle dots are textual and
  visual redundancies.
