# Design tokens — the single source of truth

Every value a screen may use. Values not in this file do not go in XAML.
All of these are pre-declared in `templates/Tokens.xaml` (light) and
`templates/Tokens.Dark.xaml` (dark overrides). Reference them by key with
`DynamicResource` so theme switching works.

## Color — light

| Token key | Value | Use |
|---|---|---|
| AppBackgroundBrush | #F3F3F3 | Window background (Mica-like) |
| LayerBackgroundBrush | #FBFBFB | Secondary panes, sidebars |
| CardBackgroundBrush | #FFFFFF | Cards, list items, surfaces |
| CardBorderBrush | #E5E5E5 | Card 1px outline (only where layering is not enough) |
| DividerBrush | #E5E5E5 | Hairline separators |
| ControlBorderBrush | #C9C9C9 | Input/button outline at rest |
| ControlBorderHoverBrush | #9A9A9A | Input outline on hover |
| TextPrimaryBrush | #1B1B1B | Headings, body |
| TextSecondaryBrush | #636363 | Labels, hints, metadata |
| TextDisabledBrush | #A0A0A0 | Disabled content |
| SubtleHoverFillBrush | #0F000000 | Hover fill on borderless items |
| SubtlePressedFillBrush | #19000000 | Pressed fill |
| AccentBrush | #005FB8 | Primary action, selection, focus |
| AccentHoverBrush | #1A6CC0 | Primary button hover |
| AccentPressedBrush | #2F7CC9 | Primary button pressed |
| OnAccentBrush | #FFFFFF | Text on accent |
| SuccessBrush | #0F7B0F | Success only |
| WarningBrush | #9D5D00 | Warning only |
| ErrorBrush | #C42B1C | Error/danger only |
| FocusVisualBrush | #1B1B1B | Keyboard focus indicator |

## Color — dark (Tokens.Dark.xaml overrides)

| Token key | Value |
|---|---|
| AppBackgroundBrush | #202020 |
| LayerBackgroundBrush | #272727 |
| CardBackgroundBrush | #2D2D2D |
| CardBorderBrush | #3D3D3D |
| DividerBrush | #353535 |
| ControlBorderBrush | #4D4D4D |
| ControlBorderHoverBrush | #7A7A7A |
| TextPrimaryBrush | #FFFFFF |
| TextSecondaryBrush | #C5C5C5 |
| TextDisabledBrush | #6E6E6E |
| SubtleHoverFillBrush | #0FFFFFFF |
| SubtlePressedFillBrush | #19FFFFFF |
| AccentBrush | #60CDFF |
| AccentHoverBrush | #74D3FF |
| AccentPressedBrush | #4CC2FF |
| OnAccentBrush | #000000 |
| SuccessBrush | #6CCB5F |
| WarningBrush | #FCE100 |
| ErrorBrush | #FF99A4 |
| FocusVisualBrush | #FFFFFF |

Rules: dark is never pure black; body text keeps ≥ 4.5:1 contrast on every
surface; the accent is re-tuned per theme (dark accent is lighter, text on it
flips to black); elevation still reads app < layer < card in both themes.

## Typography — Segoe UI Variable

| Style key | Family | Size/Line | Weight | Use |
|---|---|---|---|---|
| CaptionTextStyle | Text | 12/16 | 400 | Hints, metadata, footnotes |
| BodyTextStyle | Text | 14/20 | 400 | Default text, labels |
| BodyStrongTextStyle | Text | 14/20 | 600 | Emphasis, item titles |
| BodyLargeTextStyle | Text | 18/24 | 400 | Leads, subheaders |
| SubtitleTextStyle | Display | 20/28 | 600 | Group/section titles |
| TitleTextStyle | Display | 28/36 | 600 | Page title (one per screen) |
| DisplayTextStyle | Display | 40/52 | 600 | Big numbers, heroes (rare) |

- FontFamilyDisplay = "Segoe UI Variable Display, Segoe UI", FontFamilyText =
  "Segoe UI Variable Text, Segoe UI", FontFamilyMono = "Cascadia Mono, Consolas".
  The Segoe UI tail is the fallback for Win10/older machines (common for
  .NET Framework 4.8 deployments) where Segoe UI Variable is absent.
- Max 3 sizes and 2 weights per screen. Hierarchy comes from the ramp, never
  from color or from bold-on-everything.
- Optical sizes matter: Display family for 20px+, Text family below.
- WinForms mapping: 14px ≈ 10.5pt, 12px ≈ 9pt. Pick point sizes that hit the
  ramp at 96 DPI and keep every font from Theme.cs.

## Spacing — 4px grid

| Token key | Value | Use |
|---|---|---|
| SpacingXS | 4 | Inline gaps, icon-to-text |
| SpacingS | 8 | Between related controls |
| SpacingM | 12 | Label-to-field, card-to-card |
| SpacingL | 16 | Card/content padding |
| SpacingXL | 24 | Between form fields, between sections |
| SpacingXXL | 32 | Between major groups |
| SpacingXXXL | 48 | Screen-level breathing |

- Page padding 24 (32 on ≥1400px windows). Section gap ≥ 24. Field gap 24.
- Values outside the scale are lint warnings; `Margin="5"` is the classic
  tell of an AI-built form — the scale exists so nobody has to choose.

## Shape & elevation

| Token key | Value | Use |
|---|---|---|
| ControlCornerRadius | 4 | Buttons, inputs, chips |
| CardCornerRadius | 8 | Cards, flyouts, dialogs |
| PanelCornerRadius | 12 | Large grouped panels |
| ControlBorderThickness | 1 | Control outlines only |
| CardShadow | Blur 8 / Depth 1 / 270° / 12% | The one shadow token |

- Border radius never below 4 on interactive things; do not mix radii on one
  surface. Borders are for control outlines and dividers — depth comes from
  app → layer → card background steps plus CardShadow.

## Sizes

Baked into `Styles.xaml` as literals — pages reach these through styles, not
resource keys (`sys:Double` resources are avoided on purpose: the xmlns:sys
assembly differs between .NET Framework 4.8 and .NET 8+). If a bare number is
unavoidable, take it from this table.

| Token key | Value |
|---|---|
| ControlHeight | 32 (compact 24) |
| HitTargetMin | 40 (hard floor 24) |
| DataGridRowHeight | 32 |
| NavItemHeight | 40 |
| IconSize | 16 inline / 20 in buttons & nav |

## Motion

| Token key | Value | Use |
|---|---|---|
| DurationFast | 0:0:0.167 | Hover, small state change |
| DurationNormal | 0:0:0.25 | Selection, panel reveal |
| DurationSlow | 0:0:0.358 | Page transition, dialog enter |
| EaseOutCubic | CubicEase EaseOut | The default curve for everything entering |

- Entrance = fade + ≤ 8px slide, ease-out, once. Nothing animates at rest.
- If `SystemParameters.ClientAreaAnimation` is false or the user opted out of
  animations, ship zero animation.
- WinForms: only animate double-buffered surfaces; otherwise instant state
  changes are still fine — quiet beats broken.
