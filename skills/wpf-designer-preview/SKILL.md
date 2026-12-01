---
name: wpf-designer-preview
description: "Use when WPF UI must preview in the VS XAML designer."
version: 1.0.0
author: SakiKiaya
license: MIT
metadata:
  hermes:
    tags: [wpf, xaml-designer, design-time, qa]
    related_skills: [design-taste-wpf, ui-skill-router]
---

## When to Use

Chain AFTER `design-taste-wpf` finishes a build/update, or when the user says
the VS XAML Designer / Blend shows blank, grey, or missing parts, or when the
agent generated UI dynamically (code-built controls, ItemsSource templates,
custom controls) and editor previewability must be verified. Not for WinUI 3,
MAUI, Avalonia. Not for runtime-only concerns (animations, real data).

**Gate:** the user can see ≥ 80% of each screen's top-level interactive
controls in the designer. The agent cannot run VS — its self-score is a
prediction; only user-pasted designer screenshots confirm the gate.

## Why things go blank

The designer is a separate process with no running app: no DI container, no
services, no IO, no real data, no app startup, limited GPU. Every control
whose existence or content depends on one of those disappears. The fix is
never "make runtime work in the designer" — it is "give the designer a
design-time truth for the same shape".

## Workflow — never skip steps 4–6

1. **Inventory.** Enumerate Views / UserControls / custom controls. Per
   screen count top-level interactive controls (buttons, inputs, list items,
   tabs, cards).
2. **Static scan** each file against the blocker catalog.
3. **Apply fix recipes.** Design-time data lives in design-time view models
   only — never fake business data in runtime paths.
4. **Self-score per screen:** previewable ÷ interactive total, per-control
   verdicts with the catalog reason. Gate = ≥ 80%.
5. **Human confirm.** Ask the user to open each screen in the designer and
   paste screenshots; critique top-3 blockers per screen, fix, re-ask.
   Max 3 rounds.
6. **Report honestly** per-screen ratios with evidence; never claim ≥ 80%
   from the static scan alone. Then hand back to the design-taste-wpf QA
   loop (lint → build → app screenshots).

## Blocker catalog & fix recipes

1. **Constructor side effects** (DI resolve, file/network, singletons) crash
   the designer process → guard:
   `if (!DesignerProperties.GetIsInDesignMode(new DependencyObject())) { … }`
   around every runtime init in ctors; exceptions in ctor = whole screen
   blank — catch and degrade to design-safe state.
2. **DataContext only at runtime** → add `mc:Ignorable="d"` and
   `d:DataContext="{d:DesignInstance Type=vm:FooDesignVm, IsDesignTimeCreatable=True,
   CreateList=true}"`; the design VM needs a parameterless ctor with sample
   collections so ItemsSource renders item shapes.
3. **Text/image bound to runtime services** → design-time overrides:
   `d:Text`, `d:Source`, `d:Visibility`; never ship those `d:` values into
   runtime bindings (they are ignorable markup, safe by design).
4. **DynamicResource resolving only from App startup** → the designer loads
   App.xaml, but if tokens merge at runtime in code, merge the same
   ResourceDictionaries statically in App.xaml markup, or add the VS
   `DesignTimeResources.xaml` convention file for designer-only fallbacks.
5. **Custom control renders empty box** → default style lookup failed:
   assembly needs `[assembly: ThemeInfo(ResourceDictionaryLocation.None,
   ResourceDictionaryLocation.SourceAssembly)]` and Generic.xaml in
   `Themes/`; template parts must not be required in the constructor.
6. **Converters / markup extensions needing services** → return
   ` DependencyProperty.UnsetValue`-free design fallbacks when in design
   mode, or set `FallbackValue` on the binding.
7. **Items generated in code-behind** (the agent's favorite designer
   killer) → refactor to ItemsSource + DataTemplate driven by a design-time
   collection; if code-generation must stay, mirror an equivalent sample
   item via design VM so the shape is previewable.
8. **Localization via runtime service** → `d:Text` on the design-time value.
9. **MediaElement / ShaderEffect / 3D surfaces** → designer shows black or
   nothing: wrap with a design-time placeholder via
   `<Style.Triggers><Trigger Property="IsDesignModeHost"…` — practical
   alternative: `d:Visibility` swap to a static mock panel.
10. **Designer process crash (all files blank)** → suspect x86 native deps
    or a throwing static ctor; bisect by removing merged dictionaries and
    namespace imports one at a time.

## Dynamic-generation rules (prevent, don't repair)

- Prefer `ItemsSource` + DataTemplate over building controls in code-behind;
  designer and runtime then share one source of truth.
- Anything the agent generates at runtime gets a matching design-time
  sample so the shape is visible in the editor.
- Keep the `x:Name` surface minimal; never mutate the visual tree in
  constructors — hook `Loaded` behind the design-mode guard instead.
- New reusable visual = custom control with ThemeInfo + Generic.xaml,
  styled through the design-taste-wpf token dictionaries (no private colors).

## Output format

Per screen: `screen | interactive N | previewable N | ratio% | blockers(by catalog #) | fixed?`;
then gate line `DESIGNER PREVIEW GATE: PASS/FAIL (overall ratio)` plus the
user's screenshot evidence status.
