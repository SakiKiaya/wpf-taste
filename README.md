# wpf-taste — design skills for coding agents on WPF

Two chained agent skills that make coding agents ship desktop UI like a
Windows team would: **design-taste-wpf** builds and reviews screens at
Fluent-grade quality; **wpf-designer-preview** audits that everything is
actually visible in the XAML designer. Works with Claude Code, Codex,
Cursor, and any agent that loads SKILL.md files.

```
brief → design-taste-wpf (token system, house rules, lint gate, vision QA)
      → wpf-designer-preview (design-time audit, ≥80% designer previewability)
      → harvest (session corrections written back as rules)
```

## Skills

### design-taste-wpf
The desktop counterpart of [taste-skill](https://github.com/Leonxlnx/taste-skill),
built on Microsoft Fluent design values (verified against the official
WinUI/Fluent specs). One token system, 4px rhythm, type ramp, five states on
every control, Segoe Fluent glyphs instead of emoji, a lint gate
(`scripts/lint-wpf.ps1` → `GATE: PASS`) and a screenshot vision-QA loop
(`scripts/shoot.ps1`) replacing the browser check.

```
skills/design-taste-wpf/
├─ SKILL.md                     # house rules + 7-step workflow
├─ references/                  # tokens · antipatterns · controls · ux
│                               # critique · motion · harvest
├─ templates/                   # Tokens.xaml (light+dark) · Styles.xaml ·
│                               # App.sample.xaml · WinForms.Theme.cs
└─ scripts/                     # lint-wpf.ps1 · shoot.ps1
```

### wpf-designer-preview
Agents build UI dynamically (ItemsSource templates, code-generated controls,
custom controls) — and half of it renders blank in the VS XAML Designer.
This skill audits every screen against a 10-item blocker catalog
(design-time data, constructor side-effects, ThemeInfo/Generic.xaml,
design-mode guards…), fixes the top offenders, and gates the handoff on
**≥ 80% of top-level interactive controls visible in the editor**, confirmed
by designer screenshots.

## Install

Copy each skill folder into your agent's skills directory, e.g.:

- **Claude Code**: `~/.claude/skills/design-taste-wpf/` and
  `~/.claude/skills/wpf-designer-preview/` (or per-project `.claude/skills/`)
- **Codex**: `~/.agents/skills/...`
- **Cursor / other**: any place the client loads SKILL.md files

Or clone and copy:

```bash
git clone https://github.com/<you>/wpf-taste
cp -r wpf-taste/skills/* ~/.claude/skills/
```

Then prompt, e.g.:

> 用 design-taste-wpf 幫這個 WPF 專案的設定頁做視覺升級，跑完 lint gate、截圖 QA
> 和 wpf-designer-preview 預覽稽核再回報

## Requirements

- Windows (PowerShell 5.1+ ships with it; `pwsh` 7 also fine)
- **Targets:** .NET Framework 4.8 and .NET 8 (also 9/10). Build with
  `dotnet build` (SDK-style) or MSBuild/Visual Studio (old-style net48)
- An agent that can read screenshots (vision) for the QA loops
- For the preview gate: Visual Studio's XAML Designer (or Blend) on the
  user's machine — the agent scores statically, the user's screenshots
  confirm the gate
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

## What the lint gate checks (summary)

FAIL (blocks shipping): hardcoded hex on pages, emoji/text-character icons,
auto-generated DataGrid, below-12px text, MessageBox dialogs, WinForms theme
bypass.
WARN (fix or justify): off-grid spacing (`Margin="5"`), off-ramp font sizes,
radius drift, fixed widths on text, scroll traps, Aero-default app, accent
spending, WinForms without PerMonitorV2.

## Sources & attribution

This project is original work by SakiKiaya (MIT). It **adapts methodology**
from these upstream projects — full lineage per file in
[`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md):

- [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) (MIT) —
  workflow & finish-gate structure design-taste-wpf mirrors
- [pbakaus/impeccable](https://github.com/pbakaus/impeccable) (Apache-2.0) —
  review/critique methodology behind `references/critique.md`
- [emilkowalski/skills](https://github.com/emilkowalski/skills) (MIT) —
  motion principles behind `references/motion.md` and the learn-loop in
  `references/harvest.md`

Design values are researched from Microsoft Fluent 2 / WinUI documentation.
All token values, templates, lint rules and scripts are original to this
project. This project is not affiliated with, endorsed by, or a port of any
upstream project above.

## Honesty rules baked into the skills

Lint PASS ≠ shipped. The chain requires build → run → app screenshots →
scored rubric (design QA), then designer screenshots confirming ≥80%
previewability (preview gate), and light/dark/150%-DPI evidence for the
densest screens. No gate may be reported passed without its evidence.

MIT
