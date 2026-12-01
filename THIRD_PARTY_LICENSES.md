# Third-party licenses & sources

This skill (`design-taste-wpf`) is original work authored by SakiKiaya,
released under the MIT License, **containing material adapted from the
open-source projects listed below**. Adapted material was rewritten for the
WPF/WinForms context; the lineage of every derived file is stated here and in
a header note inside each file.

## Provenance map

| This file | Derived from | Upstream license | Nature of use |
|---|---|---|---|
| `references/critique.md` | `pbakaus/impeccable` — review/critique methodology (`reference/critique.md`, `polish`, bolder/quieter commands) | Apache-2.0 | Methodology adapted; scoring categories redefined for desktop (WPF/WinForms, Operate mode); no code or web-specific rules copied |
| `references/motion.md` | `emilkowalski/skills` (animate / review-animations principles, https://github.com/emilkowalski/skills) | MIT | Principles (durations, curves, choreography) adapted; mechanisms rewritten for WPF (RenderTransform/Storyboard) |
| `references/harvest.md` | `emilkowalski/skills` — `learn-taste` | MIT | Learn-loop flow ported; storage targets retargeted (Tokens.xaml / DESIGN.md / antipatterns) |
| `SKILL.md` workflow & finish-gate structure | `Leonxlnx/taste-skill` (https://github.com/Leonxlnx/taste-skill) | MIT | Workflow/gate structure adapted for desktop; all rules, values, templates and scripts are original, verified against Microsoft Fluent/WinUI specs |
| `references/*` (tokens, antipatterns, controls, ux), `templates/*`, `scripts/*` | Microsoft Fluent 2 / WinUI design documentation | n/a (public documentation) | Values researched and re-expressed as token spec; original authoring |

## Upstream notices (retained verbatim as required)

### pbakaus/impeccable (Apache-2.0)

Licensed under the Apache License, Version 2.0 (the full text is bundled at
`LICENSES/Apache-2.0.txt`). Per its `NOTICE` file, that project itself
includes platform reference content distilled from **ehmo's
`platform-design-skills`** (Apple HIG and Material Design 3 rules); this
skill does not copy that content, but the notice is reproduced here for
completeness as the material in `references/critique.md` derives from the same
project.

### emilkowalski/skills (MIT)

MIT License — Copyright (c) 2026 Emil Kowalski. Permission notice as in the
original; see full text below.

### Leonxlnx/taste-skill (MIT)

MIT License — Copyright (c) 2026 Leonxlnx. Permission notice as in the
original; see full text below.

---

MIT License text (applies to each upstream MIT project above):

> Permission is hereby granted, free of charge, to any person obtaining a
> copy of this software and associated documentation files (the "Software"),
> to deal in the Software without restriction, including without limitation
> the rights to use, copy, modify, merge, publish, distribute, sublicense,
> and/or sell copies of the Software, and to permit persons to whom the
> Software is furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in
> all copies or substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND...

Full original license texts: `LICENSES/Apache-2.0.txt` (bundled) and the
upstream repositories linked above.

## Upstream fingerprints (for update tracking)

Adapted content was ported **2026-12-01** against these upstream commits
(branch `main`). Verify with:
`gh api repos/<repo>/commits?path=<path>&per_page=1` (or `git log -1 <sha>`
after fetching upstream) and diff since the fingerprint to decide what to
pull in; refresh the fingerprint row + ported-on date after each sync.

| Our file | Upstream path | Commit @ date |
|---|---|---|
| references/critique.md | pbakaus/impeccable @ `skill/reference/critique.md` | `d6f9dc86c7fa` 2026-12-01 |
| " (polish/bolder/quieter) | `skill/reference/polish.md` / `bolder.md` / `quieter.md` | `31d5f6667603` 2026-11-17 / `0e5c6cbe17dd` 2026-08-13 / `18de692f6f06` 2026-11-09 |
| references/motion.md | emilkowalski/skills @ `skills/animate`, `skills/review-animations` | `0f2e23b32bb1` 2026-11-13 |
| references/harvest.md | emilkowalski/skills @ `skills/learn-taste` | `0f2e23b32bb1` 2026-11-13 |
| SKILL.md workflow & gates | Leonxlnx/taste-skill @ `skills/` | `b900a8075fd7` 2026-11-07 |

Repo HEAD at port time: impeccable `d0a9235405a0` (2026-12-01) ·
emilkowalski/skills `cdc447ac47ad` (2026-11-29) · taste-skill `952435f63ace`
(2026-11-26).

**Known deliberate divergences** (do not "fix" on sync unless the user asks):

- critique.md: upstream requires two isolated sub-agent assessments (review +
  detector/browser evidence) with a DEGRADED banner; desktop replaces the
  detector side with shoot.ps1 screenshot + rubric scoring — there is no
  XAML detector.
- harvest.md: storage targets retargeted to Tokens.xaml / DESIGN.md /
  antipatterns.md; upstream's two hard rules (user-taste-only,
  no-invented-whys) adopted 2026-12-01.
- motion.md: web mechanisms translated (RenderTransform/Storyboard instead of
  transform/opacity CSS + Motion), values preserved.
