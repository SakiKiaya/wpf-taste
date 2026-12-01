# Desktop critique playbook (update / review flow)

Methodology adapted from `pbakaus/impeccable` (Apache-2.0) review commands,
rewritten for WPF/WinForms. Use when the user asks to update, refine, audit or
"make it look better" on an EXISTING desktop screen.

## Prime directive

- **Refinement preserves.** Restyle/polish keeps the incumbent identity,
  layout language, behavior and copy. Never replace working structure to
  look modern; extend the project's existing ResourceDictionaries/theme class.
- **Redesign replaces.** Only when the user explicitly asks for a redesign:
  keep product truth (data, flows, affordances), treat the old look as
  evidence and anti-reference, and rebuild on `templates/Tokens.xaml`.
- One screen, one purpose: before scoring anything, name what element must
  win the screen. If the primary action does not win, that is problem #1.

## Scoring pass (screenshot first, code second)

Score each category 0–5 from the rendered screenshot (shoot.ps1), not from
XAML. Desktop app UI is always "Operate" mode: scanability and consistency
outrank expression; brand lives in precise details, not decoration.

1. **Purpose & primary action** — can a first-time user name the screen's job
   and find its primary action within 2 seconds?
2. **Hierarchy & scanability** — ≤3 type sizes, ≤2 weights; the eye lands in
   the right order top-to-bottom/left-to-right.
3. **Rhythm & alignment** — one grid; all spacing on the 4px scale; left
   edges line up; no orphan alignments.
4. **Tokens & consistency** — nothing hardcoded; same concept = same token
   everywhere; surfaces follow the elevation steps (no boxes in boxes).
5. **Control states** — every interactive control shows hover/pressed/
   focused/disabled (+selected); focus visual actually visible.
6. **Data states** — empty / loading / error / no-results are designed
   screens, not blanks or raw exceptions.
7. **Copy** — labels say what the thing is; sentence-case; errors state
   problem + remedy; no designer-speak or lorem left in.
8. **A11y / keyboard / DPI** — Tab order follows reading order; contrast
   ≥ 4.5:1 body / 3:1 large; nothing clips at 125%/150%.

## Fix loop

1. List findings per category with the screenshot evidence.
2. Fix the top 3 only (highest score-impact first), re-screenshot, re-score.
3. Max 3 rounds; then report honestly what remains and why.
4. Every fix must come from `tokens.md` / `antipatterns.md` values — never
   improvise a new color or size during a fix round.

## Direction dials (when the user asks for more/less)

- **"Bolder"** (bland screen): raise contrast and hierarchy — bigger Title/
  Display step, accent spend on the primary action only, stronger surface
  separation via shadow/elevation, remove a border layer. Never: extra
  colors, gradients for decoration, motion spam.
- **"Quieter"** (loud screen): desaturate to neutral surfaces, accent back
  to primary action + focus only; remove motion at rest; fewer shadows;
  more whitespace (next scale step up).
- **"Simplify"**: delete, not restyle — remove the element that earns its
  space least; merge duplicate controls before styling them.
