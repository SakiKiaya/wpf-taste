# design-taste-wpf

Agent skill that gives coding agents taste for **WPF and Windows Forms** —
the desktop counterpart of [taste-skill](https://github.com/Leonxlnx/taste-skill),
built on the Microsoft Fluent design values (verified against the official
WinUI/Fluent specs).

Makes an agent build desktop screens like a Windows team would: one token
system, 4px rhythm, type ramp, five states on every control, Segoe Fluent
glyphs instead of emoji, a lint gate, and a screenshot-based vision QA loop
replacing the browser check.

## Layout

```
wpf-taste/
├─ SKILL.md                     # house rules + 7-step workflow
├─ references/
│  ├─ tokens.md                 # full token spec (light + dark)
│  ├─ antipatterns.md           # slop catalogue with rule ids + fixes
│  ├─ controls.md               # per-control recipes
│  ├─ ux.md                     # states, a11y, DPI, vision-QA rubric
│  ├─ critique.md               # update/audit review playbook
│  ├─ motion.md                 # WPF motion spec
│  └─ harvest.md                # session-end design learn-loop
├─ templates/
│  ├─ Tokens.xaml               # light token dictionary (drop-in)
│  ├─ Tokens.Dark.xaml          # dark overrides
│  ├─ Styles.xaml               # button/input/card/grid/nav base styles
│  ├─ App.sample.xaml           # merge order sample
│  └─ WinForms.Theme.cs         # WinForms theme class
├─ scripts/
│  ├─ lint-wpf.ps1              # static gate → GATE: PASS/FAIL, exit code
│  └─ shoot.ps1                 # window screenshot for vision QA
├─ THIRD_PARTY_LICENSES.md      # provenance map + upstream notices
└─ LICENSES/
   └─ Apache-2.0.txt            # full license text (impeccable-derived files)
```

## Install

Drop this folder into your agent's skills directory, e.g.:

- **Claude Code**: `~/.claude/skills/design-taste-wpf/` (user) or
  `<repo>/.claude/skills/design-taste-wpf/` (project)
- **Codex**: `~/.agents/skills/design-taste-wpf/` or `<repo>/.agents/skills/...`
- **Cursor / other**: any place the client loads SKILL.md files

Then prompt, e.g.:

> 用 design-taste-wpf 幫這個 WPF 專案的設定頁做視覺升級，跑完 lint gate 和截圖 QA 再回報

## Requirements

- Windows (PowerShell 5.1+ ships with it; `pwsh` 7 also fine)
- **Targets:** .NET Framework 4.8 and .NET 8 (also 9/10). Build with
  `dotnet build` (SDK-style) or MSBuild/Visual Studio (old-style net48)
- An agent that can read screenshots (vision) for the QA loop
- Optional base theme libraries (both support net462+ and net8+):
  NuGet `WPF-UI` (lepoco, Fluent + Mica/Acrylic) or `ModernWpf`. On .NET 9+
  the built-in Fluent theme can be used instead. The skill's token layer
  works standalone on every target.

## Compatibility notes (net48 / net8)

- No newer-than-WPF-3.0 XAML in the templates: no `sys:Double` resources
  (mscorlib vs System.Runtime namespace differs between frameworks — sizes
  are baked into `Styles.xaml`), no `x:Bind`, no WinUI types.
- Fonts use fallback chains: `Segoe UI Variable Text, Segoe UI` and
  `Segoe Fluent Icons, Segoe MDL2 Assets` so Win10-era machines render fine.
- WinForms DPI: SDK projects use `<ApplicationHighDpiMode>PerMonitorV2`;
  .NET Framework 4.8 uses an `app.manifest` with `PerMonitorV2` — the linter
  accepts either.

## What the gate checks (summary)

FAIL (blocks shipping): hardcoded hex on pages, emoji/text-character icons,
auto-generated DataGrid, below-12px text, MessageBox dialogs, WinForms theme
bypass.
WARN (fix or justify): off-grid spacing (`Margin="5"`), off-ramp font sizes,
radius drift, fixed widths on text, scroll traps, Aero-default app, accent
spending, WinForms without PerMonitorV2.

## Sources & attribution

This skill is original work by SakiKiaya (MIT). It **adapts methodology**
from these upstream projects — full lineage per file in
[`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md):

- [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) (MIT) —
  workflow & finish-gate structure this desktop version mirrors
- [pbakaus/impeccable](https://github.com/pbakaus/impeccable) (Apache-2.0) —
  review/critique methodology behind `references/critique.md`
- [emilkowalski/skills](https://github.com/emilkowalski/skills) (MIT) —
  motion principles behind `references/motion.md` and the learn-loop in
  `references/harvest.md`

Design values are researched from Microsoft Fluent 2 / WinUI documentation.
All token values, templates, lint rules and scripts are original to this
project. This skill is not affiliated with, endorsed by, or a port of any
upstream project above.

## Honesty rules baked into the skill

Lint PASS ≠ shipped. The skill requires build → run → screenshots → scored
rubric before anything is called done, and requires light/dark/150%-DPI
evidence for the densest screens.

MIT.
