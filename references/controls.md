# Per-control recipes

What each control must look like to pass. Base styles are in
`templates/Styles.xaml`; extend those, don't restyle from scratch per page.

## Window / shell

- Custom-chrome only when the product needs it; otherwise default chrome with
  Mica backdrop (Fluent theme does this on Win11).
- Shell grid: `Auto` nav column (240–280px), `*` content. Nav items 40px tall,
  icon 20 + label Body, selected = accent pill bar 3×16px on the left +
  SubtleHoverFill, radius 4, never full-height accent blocks.
- Window title = screen name, matches the in-page Title exactly.

## Page header

One per screen: TitleTextStyle (28/600) + optional Caption line below
(TextSecondaryBrush). Primary actions sit top-right of the header row or
bottom-right of a form — one or the other, never both. 24px below to content,
page padding 24.

## Buttons

- Three kinds only: **Primary** (accent bg, OnAccent text, one per screen),
  **Default** (CardBackground + ControlBorder), **Ghost** (transparent →
  SubtleHoverFill). Height 32, padding 11/5, radius 4, min width 80 (icon-only
  32 hit-extended to 40).
- Label is a verb ("儲存", "連線"), sentence case. Destructive primary =
  ErrorBrush fill and requires a styled confirmation.
- Disabled ≠ hidden-but-grey: also drop to TextDisabledBrush and remove hover.

## Text inputs

- TextBox/ComboBox/DatePicker: height 32 (multiline grows in 32 steps),
  padding 10/5/6/6, radius 4, ControlBorderBrush → accent on focus.
- Label **above** the field (Fluent), BodyTextStyle, 4px label→field, 24px
  field→field. Inline hint under the field in Caption + TextSecondary.
- Validation: red 1px border + ErrorBrush caption under the field, shown on
  commit — not a popup, not on every keystroke.
- Placeholder text is TextSecondaryBrush and never carries meaning.

## DataGrid / list

- Explicit columns only. RowHeight 32, no vertical gridlines, horizontal
  dividers via DividerBrush at 12% presence or none.
- Header: Caption-style 600, TextSecondaryBrush, height 32, sortable ones get
  a glyph (E74E/E70D) — no ▲▼ text characters.
- Selection: SubtleHoverFill for hover, a 2px accent left bar or
  low-alpha accent fill for selection; never the default navy block.
- Row actions: ghost icon buttons revealed on hover/focus, hit target 40.
- Empty grid = designed empty state (icon 40 + one line + primary action),
  centered inside the grid area.
- Numeric columns right-aligned, tabular figures where the font allows.

## Cards

- CardBackgroundBrush, radius 8, padding 16, CardShadow. One border only when
  it sits on a same-color surface. Card header = BodyStrong 14, not a second
  page title. Interactive card = whole card is the button (hover: shadow up
  one step + 1px lift), never a "read more" link in the corner.

## Dialogs

- Fixed-size window, ResizeMode=NoResize, title = the decision ("刪除專案？").
- Body 14, 24px padding, actions bottom-right: primary + ghost, 8px apart;
  destructive primary rightmost. Esc = cancel, Enter = primary, focus lands
  on the safe button.

## Empty / loading / error

- **Empty:** glyph 40 in TextDisabled, one Sentence (~14) of what's missing,
  one primary action. Never lorem, never a shrug.
- **Loading:** skeleton shapes of the real content (radius 4 blocks) or a
  250ms fade-in on arrival — not a spinner centered in a void for <1s work.
- **Error:** what failed, why in one line, and the recovery action. Error
  glyph + ErrorBrush text (not a full red panel unless truly destructive).

## Status & feedback

- In-page InfoBar pattern: layer surface, radius 4, semantic icon + one line
  + optional action; auto-dismiss 5s for success, persistent for errors.
- Long operations: progress where it happens (determinate if %, indeterminate
  if not), cancel always reachable.

## WinForms specifics

- Layout with TableLayoutPanel column/row styles (percent + Auto), spacing
  via cell Padding from the scale; FlowLayoutPanel for chips/toolbar.
- ToolStrip: adopt ToolStripRenderProfessionalOverride or draw your own
  40px-height bar; buttons are icon glyphs 20px with tooltips, hover fill.
- ListView (Details) instead of DataGridView for simple lists: same row-height
  and header rules as DataGrid.
- Every Form ctor: `ApplyFluentTheme()`; every custom paint: double-buffered,
  antialiased text (`TextRenderingHint.ClearTypeGridFit`).
- Status via StatusStrip pinned at the bottom, Caption-style text, 24px
  side padding — not a floating Label in the middle of nothing.
