# The slop catalogue — rule ids and exact fixes

The linter (`scripts/lint-wpf.ps1`) reports these ids. FAIL blocks shipping,
WARN must be judged and fixed unless there is a written reason. Every entry:
what the AI-default looks like, and the fix.

## WPF

### FAIL-001 Hardcoded color (HEX-ON-PAGE)
`Background="#FAFAFA"`, `Foreground="Black"`, `BorderBrush="#DDD"` in page
XAML. Kills dark mode and theming instantly.
**Fix:** DynamicResource token brushes (`{DynamicResource CardBackgroundBrush}`,
`TextPrimaryBrush`, `TextSecondaryBrush`...). If a token is missing, add it to
Tokens.xaml for both themes — never inline a hex "just this once".

### FAIL-002 Emoji or text-character icon (EMOJI-ICON)
`Content="🗂 Save"`, `"»"`, `"✕"`, `"⚙"`. Renders inconsistent across DPI,
screams AI-generated, and can't be themed.
**Fix:** Segoe Fluent Icons glyph with
`FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets"` (the MDL2 tail keeps
Win10-era machines rendering) at 16px inline / 20px in buttons and nav — e.g.
&#xE74E; save, &#xE711; cancel/close, &#xE713; settings — or a crisp
SVG-as-ImageSource asset.

### FAIL-003 Auto-generated DataGrid (DATAGRID-AUTOGEN)
`<DataGrid ItemsSource="{Binding Rows}" />` with no columns → every property
in a grey box with the ugly blue selection, gridlines everywhere.
**Fix:** Explicit columns, `AutoGenerateColumns="False"`, `RowHeight` from the
token (32), `GridLinesVisibility="Horizontal"` or None, styled header
(Caption-style, secondary text, bottom divider), no `BorderThickness` soup.
See controls.md "DataGrid".

### FAIL-004 Five-stateless control (STATE-MISSING)
A Button/ListBoxItem/row style with no hover and no focus trigger — looks fine
in a resting screenshot, feels dead in hand.
**Fix:** Template triggers for IsMouseOver → SubtleHoverFill / AccentHover,
IsPressed → SubtlePressed / AccentPressed, IsKeyboardFocused → accent border +
FocusVisual. Use Styles.xaml as the base so this is automatic.

### FAIL-005 Below-ramp text (TINY-TEXT)
`FontSize="10"` / `"11"`. Illegible, especially at 150% DPI on a factory
shipped at 100%.
**Fix:** Caption 12 is the floor. If 12 "doesn't fit", the layout is wrong.

### FAIL-006 MessageBox as design (MESSAGEBOX)
`MessageBox.Show("確定要刪除嗎？")`. Modal, grey, unthemed, and a UX dead end.
**Fix:** A styled confirmation in a dialog window built from the same tokens
(title + body + primary/ghost buttons right-aligned), or inline
undo-toast for reversible actions.

### WARN-101 Off-scale spacing (OFF-GRID)
`Margin="5"`, `Padding="13"`. Rhythm drift is what makes AI screens feel
"slightly wrong".
**Fix:** Only 0/2/4/8/12/16/24/32/48/64. Use the Thickness tokens.

### WARN-102 Off-ramp font size (OFF-RAMP)
`FontSize="13"`, `FontSize="15"`, thirteen-sizes.
**Fix:** The ramp: 12 / 14 / 18 / 20 / 28 / 40.

### WARN-103 Radius drift (OFF-RADIUS)
`CornerRadius="6"`, `="10"`, `CornerRadius="0"` on buttons.
**Fix:** 4 controls / 8 cards / 12 panels / pill for chips.

### WARN-104 Fixed width on text containers (FIXED-WIDTH)
`<Border Width="240">` around copy — clips at 150% DPI and can't localize.
**Fix:** MaxWidth, MinWidth and Grid star sizing; let text drive the box.

### WARN-105 Scroll trap layout (SCROLL-TRAP)
`ScrollViewer` inside a `StackPanel`, or header in the scrollable region.
**Fix:** Grid rows `Auto` (fixed header/toolbar) + `*` (ScrollViewer). One
ScrollViewer per scrollable region, never nested.

### WARN-106 Default chrome (AERO-DEFAULT)
No ResourceDictionary merged at App level → Aero grey gradients and
SystemColors everywhere.
**Fix:** merge Tokens + Styles (App.sample.xaml), or adopt the .NET 9 Fluent
theme / WPF-UI and layer tokens on top.

### WARN-107 Three-font soup (FONT-SOUP)
Default + Arial + one downloaded display font on a screen.
**Fix:** Segoe UI Variable Display/Text (+ mono for code). Personality comes
from the ramp and the grid, not from exotic fonts.

### WARN-108 Accent as decoration (ACCENT-SPENDING)
Accent-colored headers, icon accents on everything, three "primary" buttons.
**Fix:** One primary action per screen with AccentBrush; everything else is
ghost/default. Selection and focus may use accent. Nothing else.

## WinForms

### FAIL-201 Theme circumvention (THEME-BYPASS)
`label1.ForeColor = Color.FromArgb(...)` or `new Font("Segoe UI", 12F)` in
forms. Same disease as HEX-ON-PAGE.
**Fix:** Everything from the Theme class (Theme.TextPrimary, Theme.BodyFont…).
Missing token → add it to Theme.cs.

### FAIL-202 System grey by default (GREY-BY-DEFAULT)
Untouched forms: SystemColors.Control grey, default button chrome, 9pt mixed
with 8.25pt from old Designer files.
**Fix:** Every Form ctor calls `this.ApplyFluentTheme()` (WinForms.Theme.cs);
palette and fonts come from Theme.

### FAIL-203 Emoji icon / text glyph (EMOJI-ICON)
Same as WPF: use Segoe Fluent Icons glyphs rendered by Label/Button with that
FontFamily, or PNG/emoji-free image assets.

### FAIL-204 MessageBox abuse (MESSAGEBOX)
See FAIL-006; build a themed Form dialog (fixed client size, TableLayoutPanel,
primary/ghost buttons).

### WARN-301 No PerMonitorV2 DPI (NO-DPI-AWARE)
Blurry scaled UI on 125/150% displays.
**Fix:** `<ApplicationHighDpiMode>PerMonitorV2</ApplicationHighDpiMode>` in the
csproj (SDK-style, .NET Core/5+/8) or, on .NET Framework 4.8, an
`app.manifest` declaring `<dpiAwareness>PerMonitorV2</dpiAwareness>` (plus
`dpiAware true` for downlevel). The linter accepts either.

### WARN-302 Flicker / custom paint without buffer (NO-BUFFER)
Custom OnPaint or fast-updating panels flickering.
**Fix:** DoubleBuffered = true (ApplyFluentTheme does), cache brushes, paint
small invalid regions.

### WARN-303 Anchor soup instead of layout containers (NO-LAYOUT-GRID)
Controls pinned by hand with Anchor, drift at every DPI/resize.
**Fix:** TableLayoutPanel / FlowLayoutPanel with the spacing scale for padding
and column definitions; controls inherit alignment instead of pixel Location.

### WARN-304 FlatStyle.Standard buttons (STD-BUTTON)
Default 3D grey buttons, no states.
**Fix:** Theme.ApplyButton: FlatStyle.Flat, accent for the one primary button,
hover/pressed fill from Theme, 4px radius via region or owner-draw, height 32.
