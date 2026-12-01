# Session-end design harvest (learn-loop)

Ported from `emilkowalski/skills` `learn-taste` (MIT), retargeted for the
desktop token system. Run at the END of a WPF/WinForms UI session, after the
lint gate and vision QA, when the user corrected design choices during the
task (or offers "save what I corrected").

## What to collect

Every design correction made during the session, **traced to a source**:

- what the user changed manually in XAML/theme files,
- what the user asked the agent to change in words ("too cramped", "this
  border is noise", "make the button actually primary"),
- fixes the lint gate or vision-QA rounds forced — these are evidence, not
  rule sources (see hard rules).

Skip one-off factual content; collect only repeatable design decisions.

## Hard rules (adopted from upstream learn-taste)

1. **Only the user's taste.** Every rule must trace back to something the
   user said, edited, or confirmed. A lint/vision-QA-forced fix may become a
   rule ONLY after the user confirms the intent; never write a rule just
   because it seems like good practice — that is the agent's taste, and the
   agent's taste is often what the user was correcting.
2. **Never invent a why.** If the user gave no reason, propose one marked
   *(inferred)* and get it confirmed before writing it down. A wrong why is
   worse than none: the next agent extends the reasoning to cases it does
   not fit.
3. **Rules only.** The harvest never changes component code; it writes rules.

## How to write a rule

One rule per line, imperative, with its reason:

`Never {pattern}; instead {fix} — because {reason tied to a UX outcome}.`

Example: `Never put a 1px border around cards on Layer surfaces; rely on
CardSurface + Shadow.Card — borders inside elevation read as double chrome.`

## Where it lands (order matters)

1. **Dedup first**: check `references/antipatterns.md` — if a rule already
   exists (even worded differently), do not add a second copy; strengthen
   the existing one's fix text if the new case adds information.
2. **Token-level corrections** (a color/size/shadow value was adjusted):
   patch the project's `Tokens.xaml` and mirror the change into the project
   `DESIGN.md` token table — never leave the corrected value only in page
   XAML.
3. **New behavioral rules**: append to the project-root `DESIGN.md`
   (create from scratch if absent: token table + house-rule deltas).
   DESIGN.md is the interface: next session's agent reads it before markup.
4. **Skill-level rules** (the correction generalizes to ANY desktop app,
   not just this project): surface them to the user and offer to fold into
   `antipatterns.md` / this skill — that is how taste compounds across
   projects.

## Report

Tell the user, in 2–4 lines: N corrections collected, M new rules added,
K duplicates skipped, token values changed (list), and anything held out as
project-specific.
