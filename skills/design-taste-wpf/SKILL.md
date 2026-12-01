---
name: design-taste-wpf
description: >-
  Build, restyle or review WPF and Windows Forms desktop UI at Fluent-grade
  quality: one token system, 4px rhythm, type ramp, five states on every
  control, Segoe Fluent icons, a lint gate and screenshot vision QA — instead
  of the generic grey-box AI look. Use whenever a desktop WPF/WinForms screen
  is designed, built, polished or reviewed.
---

# tasteskill for WPF / Windows Forms

Build the desktop screen a good Windows team would ship: it says plainly what
the screen is for, the primary action wins the screen, everything sits on one
grid and one type ramp, every control has its states, and nothing is hardcoded.
The bar is Windows 11 Settings, PowerToys, and well-built Line/Linear-grade
desktop apps — in WPF or WinForms.

This skill needs **Windows**. PowerShell 5.1+ ships with it. The verify step
needs `dotnet build` (SDK-style projects) or MSBuild (old-style .NET Framework
4.8 / Visual Studio projects). Vision QA needs an agent that can read
screenshots.

**Supported targets:** WPF on .NET Framework 4.8, .NET 8, .NET 9/10, and
Windows Forms on .NET Framework 4.8 / .NET 8+. The token dictionaries and
styles are pure WPF 3.0-era markup (no newer XAML features), so they compile
on all of them.

## When to use

- Building a new WPF (.NET Framework 4.8, .NET 8/9/10) or Windows Forms
  screen, page or shell.
- Restyling or auditing an existing desktop app that looks generic, grey or
  "Win32 from 2008".
- Reviewing XAML/Designer code for design quality before shipping.

Not for: WinUI 3 / UWP (use Microsoft's winui-design skill), MAUI, Avalonia,
or web.

## Workflow — never skip steps 4 to 6

0. **Classify first.** WPF or WinForms? New or existing? If existing, read the
   project's own ResourceDictionaries / theme class first and extend them;
   never replace an established design system to look modern.
1. **Bootstrap the token layer.**
   - WPF: merge `templates/Tokens.xaml` (light) + `templates/Tokens.Dark.xaml`
     + `templates/Styles.xaml` into App.xaml (see `templates/App.sample.xaml`).
     Base theme depends on the target framework:
     | Target | Base theme |
     |---|---|
     | .NET 9 / 10 | built-in Fluent theme (pack URI, see App.sample) |
     | .NET 8 | NuGet `WPF-UI` (4.x) or `ModernWpf` — or tokens-only, standalone |
     | .NET Framework 4.8 | NuGet `WPF-UI` (4.x supports net462+) or `ModernWpf` — or tokens-only, standalone |
     The token dictionary works with or without a library; merge tokens LAST
     so they win. Fonts carry fallbacks (Segoe UI Variable → Segoe UI,
     Segoe Fluent Icons → Segoe MDL2 Assets) for Win10-era machines.
   - WinForms: copy `templates/WinForms.Theme.cs` as the single theme class.
     All colors, fonts and paddings come from it. Enforce PerMonitorV2 DPI.
2. **Plan the screen before markup.** One screen, one purpose. Pick an
   archetype (nav shell, list + detail, form, dashboard, settings) and decide
   what element must win. The AI default — sidebar + card soup + table — is a
   last resort, not a plan.
3. **Build with rules below.** Zero hardcoded colors, off-scale margins,
   off-ramp font sizes, emoji icons.
4. **Lint gate.** Run `pwsh scripts/lint-wpf.ps1 -Path <project>`. The build is
   not done until the last line reads `GATE: PASS`. Fix every FAIL; read
   `references/antipatterns.md` for the fix of each rule id.
5. **Build & run.** `dotnet build` (or MSBuild for WinForms .NET Framework).
   A lint PASS with a broken build is a FAIL.
6. **Vision QA loop.** Run the app; for every screen capture with
   `pwsh scripts/shoot.ps1 -Title "<window title>" -Out shot.png`. Critique
   each screenshot against the rubric in `references/ux.md`, fix the top three
   problems, re-capture. Three rounds max, then report the state honestly.

## House rules (these win over everything else)

1. **One token system.** No hex colors, FontSize numbers or off-scale margins
   in page XAML; everything is a DynamicResource. In WinForms no
   `Color.FromArgb` / `new Font` outside the theme class.
2. **4px rhythm.** Spacing only from 4 / 8 / 12 / 16 / 24 / 32 / 48. Sections
   ≥ 24 apart; page padding 24 (32 on wide windows).
3. **Type ramp, ≤ 3 sizes and 2 weights per screen.** Caption 12 · Body 14 ·
   BodyLarge 18 · Subtitle 20 · Title 28 · Display 40, weights 400/600 only.
   Segoe UI Variable Display for titles, Text for body. Never below 12px.
4. **One accent, and it means "act here".** Accent = primary action, selection
   and focus, nowhere else. Success/warning/error are reserved for their
   meaning. Decoration never spends the accent.
5. **Elevation by layering, not borders.** Surface steps (app → layer → card)
   plus one shadow token do the work; a 1px border only for control outlines
   and dividers. No boxes inside boxes.
6. **Every interactive control has five states** — default, hover, pressed,
   focused, disabled (+ selected where relevant). A control that shows no
   hover or focus change is a FAIL, no matter what it looks like at rest.
7. **Motion is quiet.** 100–250ms, ease-out for entrances, nothing loops at
   rest, respect "reduce animations". If motion can't be smooth at 150% DPI,
   cut it. (WinForms: never animate a control that isn't double-buffered.)
8. **Icons are glyphs, not emoji.** Segoe Fluent Icons glyph runs, 16 or 20px,
   from the icon set — never emoji, never ASCII arrows or ✕ ⚙ typed as text.
9. **Density is chosen, not default.** Control height 32 (compact 24), hit
   targets ≥ 40×40, DataGrid rows ≥ 32px, form fields 24 apart. Nothing clips
   at 125% or 150% DPI — if it clips at one, the whole build fails QA.
10. **States of the data are designed.** Empty, loading and error are screens
    you draw — a blank pane is not an empty state. Inline validation beats
    dialogs; a styled confirmation beats `MessageBox.Show`.

## Do not ship (quick check)

- Default Aero/grey background or `SystemColors.Control` grey.
- Auto-generated DataGrid with all columns and no styling.
- `Margin="5"`, `FontSize="13"`, `Foreground="Black"`, hex colors in pages.
- Emoji or text characters as icons; three fonts on one screen.
- Hand cursor on nothing, focus visual nowhere, Tab order scrambled.
- `MessageBox.Show` for confirmations or errors.
- A screen where the primary action is not the most prominent thing on it.

## References

- `references/tokens.md` — the full spec: colors light+dark, type ramp,
  spacing, radius, shadows, motion. Look values up here; don't improvise.
- `references/antipatterns.md` — the slop catalogue with rule ids and exact
  fixes. Read before shipping any screen.
- `references/controls.md` — per-control recipes: DataGrid, forms, nav shell,
  dialogs, empty/loading/error, buttons.
- `references/ux.md` — interaction states, accessibility, keyboard, DPI, and
  the vision-QA rubric used in step 6.
- `references/critique.md` — review playbook for EXISTING screens (adapted
  from pbakaus/impeccable, Apache-2.0): 8-category scoring, 3-round fix loop,
  bolder/quieter dials. Read when the task is an update/audit, not a new build.
- `references/motion.md` — WPF motion spec (principles adapted from
  emilkowalski/skills, MIT): durations, curves, animatable properties,
  choreography. Read before adding or reviewing any animation.
- `references/harvest.md` — session-end learn-loop (ported from
  emilkowalski/skills learn-taste): harvest design corrections back into
  DESIGN.md / Tokens.xaml / antipatterns.md.
