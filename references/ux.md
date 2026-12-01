# UX bar, accessibility, and the vision-QA rubric

## The five states, in contract form

Every interactive element must visibly answer these questions:

| State | Answer | Token |
|---|---|---|
| Default | "I exist" | control surface + ControlBorderBrush |
| Hover | "you can act" | SubtleHoverFill / AccentHover / ControlBorderHover |
| Pressed | "engaging now" | SubtlePressed / AccentPressed |
| Focus (keyboard) | "Enter runs this" | accent outline + FocusVisualBrush |
| Disabled | "not now, and why" | TextDisabled + no hover, tooltip/inline reason |
| Selected (lists) | "this is the one" | 2px accent bar or low-alpha accent fill |

If a resting screenshot cannot tell hover/focus apart, the state exists but
the design doesn't. Fail it.

## Keyboard & focus

- Full Tab order that follows visual order; Tab/Shift-Tab never jumps columns
  chaotically. Enter triggers the page's primary button (IsDefault), Esc the
  cancel (IsCancel).
- Focus visual is never removed (`FocusVisualStyle` stays). Mouse focus and
  keyboard focus look different (WPF does this by default — don't override it
  away).
- List/Nav: arrow keys move selection; grids: Home/End/Ctrl-Left to the edge.
- Every icon-only button has an AutomationProperties.Name / AccessibleName.

## Contrast & legibility

- Body text ≥ 4.5:1 on its surface, large text (≥18px/600+) ≥ 3:1,
  non-text UI (borders, icons, focus outline) ≥ 3:1.
- Text never sits on a busy image without a scrim.
- Secondary gray is TextSecondaryBrush (#636363 light / #C5C5C5 dark), not
  an invented lighter gray — that is how AI screens go illegible.
- Red/green alone never carries meaning (add an icon/word).

## DPI

- Everything in DIPs (WPF) or with PerMonitorV2 (WinForms); no
  `Width="123"` around text.
- QA **must** include one capture at 150% scaling of the densest screen.
  Clipped descenders (g/p/q), cut button labels, or cramped rows = FAIL
  regardless of how good 100% looks.

## Vision-QA rubric (step 6 of the workflow)

Capture every screen with `scripts/shoot.ps1`, both themes if supported,
plus one 150% shot. Score each dimension 0–2 and fix the top three deficits,
then re-capture (max 3 rounds):

1. **Purpose** — can a stranger say what this screen is for and what to do
   first, in 3 seconds? Is the primary action the most prominent thing?
2. **Hierarchy** — exactly one Title dominating; ≤3 type sizes; grouping
   readable by whitespace alone (squint test).
3. **Rhythm & alignment** — left edges line up on one grid; spacing feels
   metronomic; nothing at a one-off 5px/13px value.
4. **Color discipline** — one accent, spent only on the action/selection/
   focus; semantic colors only where semantic; backgrounds on the app→layer→
   card steps.
5. **States & affordance** — hoverable things look hoverable (or proven in a
   second capture with the cursor over them); focus visible; disabled clearly
   disabled; empty/loading/error states designed if reachable.
6. **Finish** — icons from one family, no emoji, no clipped text at 150%,
   numbers aligned, no stray borders/shadows, dark theme re-checked (elevation
   still reads, accent still passes contrast).

Verdict format for the report: per-screen PASS/WARN/FAIL per dimension, what
was fixed each round, what remains and why. Never claim "looks good" without
the shots behind it.

## Accessibility quick list

- AutomationProperties.Name (WPF) / AccessibleName (WinForms) on every
  actionable element without a visible label.
- Live regions: status/progress text announces changes
  (AutomationProperties.LiveSetting / AccessibleObject role).
- Hit targets ≥ 40×40 (hard floor 24). Spacing between targets ≥ 8.
- Reduced-motion respected; sounds optional, never the only feedback.
