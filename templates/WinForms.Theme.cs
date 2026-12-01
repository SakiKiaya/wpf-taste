// design-taste-wpf — WinForms theme (single source of truth).
// Copy into the project as Theme.cs. Forms call this.ApplyFluentTheme() in
// their constructor. No Color.FromArgb / new Font anywhere else in the app.
// Values mirror templates/Tokens.xaml — change both files together.
using System;
using System.Drawing;
using System.Windows.Forms;

namespace YourApp // change to your namespace
{
    public static class Theme
    {
        // Color / neutral (light). For dark: swap these values (see tokens.md).
        public static readonly Color AppBackground = Color.FromArgb(0xF3, 0xF3, 0xF3);
        public static readonly Color LayerBackground = Color.FromArgb(0xFB, 0xFB, 0xFB);
        public static readonly Color CardBackground = Color.White;
        public static readonly Color CardBorder = Color.FromArgb(0xE5, 0xE5, 0xE5);
        public static readonly Color Divider = Color.FromArgb(0xE5, 0xE5, 0xE5);
        public static readonly Color ControlBorder = Color.FromArgb(0xC9, 0xC9, 0xC9);
        public static readonly Color ControlBorderHover = Color.FromArgb(0x9A, 0x9A, 0x9A);
        public static readonly Color TextPrimary = Color.FromArgb(0x1B, 0x1B, 0x1B);
        public static readonly Color TextSecondary = Color.FromArgb(0x63, 0x63, 0x63);
        public static readonly Color TextDisabled = Color.FromArgb(0xA0, 0xA0, 0xA0);
        public static readonly Color SubtleHoverFill = Color.FromArgb(0x0F, 0x00, 0x00, 0x00);
        public static readonly Color SubtlePressedFill = Color.FromArgb(0x19, 0x00, 0x00, 0x00);

        // Color / accent + semantic
        public static readonly Color Accent = Color.FromArgb(0x00, 0x5F, 0xB8);
        public static readonly Color AccentHover = Color.FromArgb(0x1A, 0x6C, 0xC0);
        public static readonly Color AccentPressed = Color.FromArgb(0x2F, 0x7C, 0xC9);
        public static readonly Color OnAccent = Color.White;
        public static readonly Color Success = Color.FromArgb(0x0F, 0x7B, 0x0F);
        public static readonly Color Warning = Color.FromArgb(0x9D, 0x5D, 0x00);
        public static readonly Color Error = Color.FromArgb(0xC4, 0x2B, 0x1C);

        // Typography — point sizes chosen to hit the pixel ramp at 96 DPI.
        public static readonly FontFamily TextFamily = new FontFamily("Segoe UI Variable Text");
        public static readonly Font CaptionFont = new Font(TextFamily, 9f);        // ~12px
        public static readonly Font BodyFont = new Font(TextFamily, 10.5f);       // ~14px
        public static readonly Font BodyStrongFont = new Font(TextFamily, 10.5f, FontStyle.Bold);
        public static readonly Font SubtitleFont = new Font(new FontFamily("Segoe UI Variable Display"), 13.5f, FontStyle.Bold); // ~18-20px
        public static readonly Font TitleFont = new Font(new FontFamily("Segoe UI Variable Display"), 18f, FontStyle.Bold);     // ~24-28px

        // Sizes (4px grid)
        public const int ControlHeight = 32;
        public const int HitTargetMin = 40;
        public const int PagePadding = 24;
        public const int GapXS = 4, GapS = 8, GapM = 12, GapL = 16, GapXL = 24, GapXXL = 32;

        /// <summary>Apply in every Form constructor: this.ApplyFluentTheme();</summary>
        public static void ApplyFluentTheme(this Form form)
        {
            form.Font = BodyFont;
            form.BackColor = AppBackground;
            form.ForeColor = TextPrimary;
            form.DoubleBuffered = true; // protected; reflection-free via subclass pattern:
            try
            {
                typeof(Form).GetProperty("DoubleBuffered",
                    System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.NonPublic)
                    ?.SetValue(form, true);
            }
            catch { /* non-fatal */ }
            ApplyButtons(form);
        }

        /// <summary>One primary button per screen; the rest default/ghost.</summary>
        public static void ApplyButtons(Control root)
        {
            foreach (Control c in root.Controls)
            {
                if (c is Button b)
                {
                    b.FlatStyle = FlatStyle.Flat;
                    b.Height = ControlHeight;
                    b.MinimumSize = new Size(80, ControlHeight);
                    b.BackColor = CardBackground;
                    b.ForeColor = TextPrimary;
                    b.FlatAppearance.BorderColor = ControlBorder;
                    b.FlatAppearance.BorderSize = 1;
                    b.FlatAppearance.MouseOverBackColor = SubtleHoverFill;
                    b.FlatAppearance.MouseDownBackColor = SubtlePressedFill;
                    b.TabStop = true; // focus visual stays — never TabStop=false
                }
                else if (c is TextBox t)
                {
                    t.BorderStyle = BorderStyle.FixedSingle;
                    t.BackColor = CardBackground;
                    t.ForeColor = TextPrimary;
                }
                else if (c is Panel p && p.Tag is string tag && tag == "card")
                {
                    p.BackColor = CardBackground;
                    p.Padding = new Padding(GapL);
                }
                if (c.HasChildren) ApplyButtons(c);
            }
        }

        public static void StyleAsPrimary(Button b)
        {
            b.BackColor = Accent;
            b.ForeColor = OnAccent;
            b.FlatAppearance.BorderColor = Accent;
            b.FlatAppearance.MouseOverBackColor = AccentHover;
            b.FlatAppearance.MouseDownBackColor = AccentPressed;
            b.Font = BodyStrongFont;
        }

        public static void StyleAsGhost(Button b)
        {
            b.BackColor = Color.Transparent;
            b.FlatAppearance.BorderSize = 0;
            b.FlatAppearance.MouseOverBackColor = SubtleHoverFill;
            b.FlatAppearance.MouseDownBackColor = SubtlePressedFill;
        }
    }
}
