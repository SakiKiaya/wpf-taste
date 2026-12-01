# design-taste-wpf — lint gate.
# Usage:  pwsh scripts/lint-wpf.ps1 -Path <project-root> [-Strict]
# Exit 1 (GATE: FAIL) when any FAIL-level finding exists, or WARN under -Strict.
# Rule ids map to references/antipatterns.md.
param(
    [string]$Path = ".",
    [switch]$Strict
)
$ErrorActionPreference = 'Stop'

$script:fail = 0
$script:warn = 0
$script:finds = New-Object System.Collections.ArrayList

function Add-Find([string]$Level, [string]$Id, [string]$File, [int]$Line, [string]$Text) {
    $t = $Text.Trim()
    if ($t.Length -gt 90) { $t = $t.Substring(0, 87) + "..." }
    [void]$script:finds.Add([pscustomobject]@{ Level = $Level; Id = $Id; File = $File; Line = $Line; Text = $t })
    if ($Level -eq 'FAIL') { $script:fail = $script:fail + 1 } else { $script:warn = $script:warn + 1 }
}

$scale  = @(0, 2, 4, 8, 12, 16, 24, 32, 48, 64, 72, 96)
$ramp   = @(12, 14, 16, 18, 20, 24, 28, 40, 68)
$radius = @(0, 4, 8, 12, 16, 20, 999)

# emoji / dingbat ranges (PUA E000-F8FF = legit Fluent glyph runs, not flagged)
$emojiPattern = '[\u2600-\u27BF\u2B00-\u2BFF]|[\uD83C-\uDBFF][\uDC00-\uDFFF]'
$skipPath = '\\(obj|bin|packages|node_modules|\.git|TestResults)\\|/obj/|/bin/'

function Get-Candidates([string[]]$Include) {
    Get-ChildItem -Path $Path -Recurse -Include $Include -File -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -notmatch $skipPath }
}

# ---------- XAML ----------
foreach ($f in (Get-Candidates @('*.xaml'))) {
    $isTemplate = $f.Name -match '^(Tokens(\.Dark)?|Styles)\.xaml$' -or $f.FullName -match '\\templates\\'
    $lines = Get-Content -LiteralPath $f.FullName -Encoding UTF8
    $n = 0
    foreach ($line in $lines) {
        $n++
        if ($line -match 'Segoe Fluent Icons|Segoe MDL2|FontFamily="[^"]*Icons') { continue }

        if (-not $isTemplate -and $line -match '(Foreground|Background|BorderBrush|Fill|Stroke|Color|CaretBrush|SelectionBrush)\s*=\s*"#') {
            Add-Find 'FAIL' 'FAIL-001 HEX-ON-PAGE' $f.FullName $n $line
        }
        if ($line -match $emojiPattern) {
            Add-Find 'FAIL' 'FAIL-002 EMOJI-ICON' $f.FullName $n $line
        }
        if ($line -match 'FontSize\s*=\s*"?([0-9]+(?:\.[0-9]+)?)"?') {
            $v = [double]$Matches[1]
            if ($v -lt 12) {
                Add-Find 'FAIL' 'FAIL-005 TINY-TEXT' $f.FullName $n $line
            } elseif (-not $isTemplate -and $ramp -notcontains [int]$v) {
                Add-Find 'WARN' 'WARN-102 OFF-RAMP' $f.FullName $n $line
            }
        }
        if (-not $isTemplate -and $line -match '(?:Margin|Padding)\s*=\s*"([0-9][0-9,\s\.]*)"\s*/?>?') {
            $nums = $Matches[1] -split '[,\s]+' | Where-Object { $_ -ne '' }
            foreach ($x in $nums) {
                $av = [Math]::Abs([double]$x)
                if ($scale -notcontains [int]$av) {
                    Add-Find 'WARN' 'WARN-101 OFF-GRID' $f.FullName $n $line
                    break
                }
            }
        }
        if (-not $isTemplate -and $line -match 'CornerRadius\s*=\s*"([0-9,\s\.]+)"') {
            $nums = $Matches[1] -split '[,\s]+' | Where-Object { $_ -ne '' }
            foreach ($x in $nums) {
                if ($radius -notcontains [int]([double]$x)) {
                    Add-Find 'WARN' 'WARN-103 OFF-RADIUS' $f.FullName $n $line
                    break
                }
            }
        }
        if (-not $isTemplate -and $line -match '<(Border|Grid|StackPanel|UserControl)\b[^>]*\sWidth\s*=\s*"\d+"') {
            Add-Find 'WARN' 'WARN-104 FIXED-WIDTH' $f.FullName $n $line
        }
        if ($line -match 'MessageBox\.Show\s*\(') {
            Add-Find 'FAIL' 'FAIL-006 MESSAGEBOX' $f.FullName $n $line
        }
    }
    # DataGrid blocks: autogen / unstyled
    $text = [System.IO.File]::ReadAllText($f.FullName)
    foreach ($m in [regex]::Matches($text, '<DataGrid\b[\s\S]*?(?:</DataGrid>|/>)')) {
        $block = $m.Value
        $ln = ([regex]::Matches($text.Substring(0, $m.Index), "`n")).Count + 1
        if ($block -notmatch '<DataGrid\w*Column') {
            Add-Find 'FAIL' 'FAIL-003 DATAGRID-AUTOGEN' $f.FullName $ln '<DataGrid with no explicit columns>'
        } elseif ($block -notmatch 'Style\s*=\s*"\{') {
            Add-Find 'WARN' 'WARN-109 DATAGRID-UNSTYLED' $f.FullName $ln 'DataGrid without DataGridFluentStyle'
        }
    }
}

# ---------- C# ----------
foreach ($f in (Get-Candidates @('*.cs'))) {
    $isTheme = $f.Name -match '^(Theme|WinForms\.Theme)\.cs$'
    $lines = Get-Content -LiteralPath $f.FullName -Encoding UTF8
    $n = 0
    foreach ($line in $lines) {
        $n++
        if ($line -match '//\s*lint-ok') { continue }
        if (-not $isTheme -and ($line -match 'Color\.FromArgb' -or $line -match 'new\s+Font\s*\(')) {
            Add-Find 'FAIL' 'FAIL-201 THEME-BYPASS' $f.FullName $n $line
        }
        if ($line -match $emojiPattern -and $line -notmatch 'FontFamily.*Icons') {
            Add-Find 'FAIL' 'FAIL-203 EMOJI-ICON' $f.FullName $n $line
        }
        if ($line -match 'MessageBox\.Show\s*\(') {
            Add-Find 'FAIL' 'FAIL-204 MESSAGEBOX' $f.FullName $n $line
        }
    }
}

# ---------- WinForms DPI ----------
$csprojs = Get-Candidates @('*.csproj')
# SDK-style uses <UseWindowsForms>; old-style net48 projects reference
# System.Windows.Forms directly — detect both.
$winforms = $csprojs | Where-Object {
    $raw = Get-Content -LiteralPath $_.FullName -Raw
    ($raw -match 'UseWindowsForms') -or ($raw -match 'System\.Windows\.Forms')
}
if ($winforms) {
    $dpiOk = $false
    foreach ($p in $csprojs) {
        if ((Get-Content -LiteralPath $p.FullName -Raw) -match 'PerMonitorV2') { $dpiOk = $true }
    }
    # net48 declares DPI in app.manifest / App.config instead
    $cfgs = Get-Candidates @('app.manifest', 'App.config', 'app.config')
    foreach ($c in $cfgs) {
        if ((Get-Content -LiteralPath $c.FullName -Raw) -match 'PerMonitorV2') { $dpiOk = $true }
    }
    if (-not $dpiOk) { Add-Find 'WARN' 'WARN-301 NO-DPI-AWARE' $Path 0 'WinForms without PerMonitorV2 (csproj / app.manifest / App.config)' }
}

# ---------- report ----------
foreach ($x in $script:finds) {
    Write-Output ("{0,-4} {1,-28} {2}:{3}  {4}" -f $x.Level, $x.Id, $x.File, $x.Line, $x.Text)
}
Write-Output ("---- {0} FAIL / {1} WARN ----" -f $script:fail, $script:warn)
$gateFail = $script:fail -gt 0 -or ($Strict -and $script:warn -gt 0)
if ($gateFail) { Write-Output 'GATE: FAIL' } else { Write-Output 'GATE: PASS' }
if ($gateFail) { exit 1 } else { exit 0 }
