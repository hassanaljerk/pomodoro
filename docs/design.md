# Design plan — Pomodoro

Written before the UI work, following the `frontend-design` skill: plan, review
against the generic defaults, then build. Re-read this before any screen work.

## Brief (derived — the owner gave no visual direction)

- **Product:** a Pomodoro timer on a phone.
- **Audience:** someone about to start focused work, often one-handed, often in
  low light, glancing at the phone rather than studying it.
- **Job of the screen:** show the remaining time legibly from arm's length, make
  the next action obvious, and otherwise stay out of the way.

## Concept: the instrument, not the app

A kitchen timer is a physical object you set and then ignore. The screen borrows
that: a quiet, single-surface field, one number that carries all the weight, and
a small physical trace of where you are in the cycle.

**The one bold decision:** the field colour is the state. Focus, short break and
long break each tint the whole background, so the phase is readable peripherally
without reading a label. Everything else stays quiet.

## Tokens

### Colour

| Token | Light | Dark | Role |
| --- | --- | --- | --- |
| `field.focus` | `#E7ECE7` | `#16241F` | Focus phase background |
| `field.shortBreak` | `#E7EBF1` | `#1B2230` | Short break background |
| `field.longBreak` | `#ECE7EF` | `#241E2A` | Long break background |
| `ink` | `#191C1A` | `#F2F4F2` | The numeral and primary text |
| `inkMuted` | `#5C6560` | `#A8B2AC` | Phase label, secondary text |
| `signal` | `#E9B949` | `#E9B949` | Running state, active cycle tick |
| `signalInk` | `#1A1508` | `#1A1508` | Text on `signal` |
| `outline` | `#B9C2BC` | `#3A4642` | Inactive ticks, dividers |

Deliberately absent: pure black, pure white, gradients, shadows.

### Type

One family (the platform sans — Roboto), three roles, no serif:

| Role | Size / weight | Notes |
| --- | --- | --- |
| Numeral | 96 / 300, `tabularFigures` | The only large element. Tabular figures stop the digits from shifting as time passes |
| Phase label | 15 / 500, sentence case | Directly under the numeral |
| Supporting | 13 / 400, muted | One line maximum |

A display face is deferred: bundling a font asset needs a verified build, and the
platform sans with tabular figures already reads cleanly at 96pt.

### Layout

Single column, centred on the optical centre (slightly above true centre), safe
padding 24. Controls sit at thumb height, not under the numeral.

```
┌─────────────────────────────┐
│  Pomodoro                   │  small, muted, top-left
│                             │
│          ○ ○ ○ ○            │  cycle ticks — 4 focus sessions
│                             │
│          25:00              │  the one bold element
│          Focus              │  phase, sentence case, muted
│                             │
│                             │
│   [  Start  ]    ↺     ⏭    │  Task 9: primary + reset + skip
└─────────────────────────────┘
```

Alignment: centred. The subject is a single number on a dial, not a document, so
left-aligned text would fight the symmetry.

## Review against the generic defaults

Checked against the tells listed in the skill, and what was changed:

- *Cream `#F4F1EA` + high-contrast serif + terracotta* → rejected. Surfaces are
  cool chalk/pine, there is no serif, and the accent is amber rather than clay.
- *Near-black + acid green* → rejected. Dark fields are desaturated
  pine/slate/aubergine, never `#000`, and there is no neon accent.
- *SaaS cards, one radius everywhere, `rgba(0,0,0,.1)` shadows* → no cards at all.
- *All-caps eyebrow labels, `A · B · C` meta strings* → none.
- *Numbered `01 / 02 / 03` markers* → the four ticks are dots, and they earn
  their place because the content genuinely is a cycle of four.
- *Fade-and-slide entrance on everything* → motion is reserved for the phase
  change (the field cross-fades, the ticks advance), which answers what happened.

## Principles

1. One bold element per screen. If the numeral is not the loudest thing, remove
   whatever is competing with it.
2. Colour encodes state, never decoration.
3. No container boxes. Space and type do the grouping.
4. The screen must be readable at arm's length in bright light and dim light.
5. When in doubt, delete an element rather than shrink it.

## Implementation notes

- Raw hex values live in `lib/core/theme/app_palette.dart`; `app_theme.dart`
  derives the Material 3 schemes from them.
- Phase tinting needs a `ThemeExtension` so widgets can read the current phase
  colour; that lands with the timer UI (Task 9), not before.
- Accessibility floor: contrast of `ink` on every `field` is above 7:1; the
  signal colour is only used on non-text elements or on `signalInk`.
