# WPF motion spec

Principles adapted from `emilkowalski/skills` (MIT) — animation taste rules
translated from web/Motion to WPF mechanisms. Load this BEFORE adding or
reviewing any animation. House rule 7 (motion is quiet) always wins.

## Duration & curve table (use these values, don't improvise)

- Hover feedback: **100–150ms**, ease-out.
- Enter (control/panel/modal appears): **150–250ms**, ease-out — starts fast,
  lands soft. Never ease-in on an enter.
- Exit: **100–150ms**, ease-in — leaves slowly, accelerates away. Exits are
  always shorter than enters.
- Modal/dialog: enter 200–250ms ease-out + slight rise (8–12px `TranslateY`
  equivalent) + opacity 0→1 together, single choreographed beat.
- Page/pane transition: 250–350ms max; content fades, doesn't slide across
  half the window.
- Curve shapes: use `CubicEase` — ease-out ≈ EasingMode=EaseOut with
  (0.33, 1, 0.68, 1); prefer one shared `EaseOut` resource across the app.
- Spring/overshoot: only for playful moments (max 1 per screen); business
  screens stay linear-eased.

## What may animate (WPF-specific, this is the perf boundary)

- Animate **only** `RenderTransform` (Translate/Scale/Rotate/Transform) and
  `Opacity`. These stay on the compose path.
- **Never** animate `Width/Height/Margin/Padding` (layout pass every frame);
  use RenderTransform scale or a clipped reveal instead. `LayoutTransform`
  animation = layout re-run = FAIL.
- No `BlurEffect`/`DropShadowEffect` animation (software path, frame drops);
  cross-fade between two pre-rendered shadows if needed.
- Scaled text stays crisp: set `TextOptions.TextFormattingMode="Display"`
  and `BitmapScalingMode="HighQuality"` on animated containers.
- During a transition set `IsHitTestVisible="False"` on the animating
  container; nothing may be clickable mid-flight.
- Stagger groups: same curve, `BeginTime` steps of 20–50ms, total group
  ≤ 400ms. Animate children individually, not the container as one slab.

## Choreography (multi-element moments)

Decide before coding: what **leads** (usually the container/surface), what
**follows** (contents, 30–50ms behind), what runs **in parallel** (shadow),
and what must **not move at all** (title, nav, primary action label — moving
text during a transition makes it unreadable). One storyboard, one purpose;
two moments animating independently at once = FAIL.

## Restraint & platform correctness

- Nothing loops at rest; spinners are the only perpetual motion, ≤ 1/s.
- Respect the system setting: `SystemParameters.ClientAreaAnimation` false →
  ship instant state changes, keep only opacity fades ≤ 100ms.
- Focus rectangle never animates.
- WinForms: only animate owner-drawn, double-buffered surfaces (`ControlStyles
  .OptimizedDoubleBuffer` set); never animate stock controls' geometry.
- QA: at 150% DPI a dropped-frame stutter disqualifies the animation — cut
  it rather than optimize endlessly (house rule 7).
