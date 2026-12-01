# design-taste-wpf — window screenshot for vision QA.
# Usage:
#   pwsh scripts/shoot.ps1 -Title "MyApp - Settings" -Out shots/settings-100.png
#   pwsh scripts/shoot.ps1 -Name MyApp -Out shots/main.png
#   pwsh scripts/shoot.ps1 -FullScreen -Out shots/desktop.png
# Brings the window to front, waits, captures physical pixels (DPI aware).
param(
    [string]$Title,
    [string]$Name,
    [switch]$FullScreen,
    [string]$Out = "shot.png",
    [int]$DelayMs = 500
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

if (-not $FullScreen) {
    if (-not ('Win32Cap' -as [type])) {
        $sig = @'
using System;
using System.Runtime.InteropServices;
public static class Win32Cap {
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left; public int Top; public int Right; public int Bottom; }
}
'@
        Add-Type -TypeDefinition $sig
    }
    [void][Win32Cap]::SetProcessDPIAware()

    $wins = Get-Process | Where-Object { $_.MainWindowHandle -ne 0 }
    if ($Name)  { $wins = $wins | Where-Object { $_.ProcessName -like "*$Name*" } }
    if ($Title) { $wins = $wins | Where-Object { $_.MainWindowTitle -like "*$Title*" } }
    if (-not $wins -or @($wins).Count -eq 0) {
        Write-Output 'NO MATCH. Open windows:'
        Get-Process | Where-Object { $_.MainWindowHandle -ne 0 } |
            ForEach-Object { Write-Output ("  [{0}] {1}" -f $_.ProcessName, $_.MainWindowTitle) }
        exit 2
    }
    $win = @($wins)[0]
    $h = $win.MainWindowHandle
    if ([Win32Cap]::IsIconic($h)) { [void][Win32Cap]::ShowWindow($h, 9) }  # SW_RESTORE
    [void][Win32Cap]::SetForegroundWindow($h)
    Start-Sleep -Milliseconds $DelayMs

    $rect = New-Object Win32Cap+RECT
    if (-not [Win32Cap]::GetWindowRect($h, [ref]$rect)) { Write-Output 'GetWindowRect failed'; exit 3 }
    $w = $rect.Right - $rect.Left
    $hh = $rect.Bottom - $rect.Top
    if ($w -lt 10 -or $hh -lt 10) { Write-Output 'Window too small / offscreen'; exit 3 }

    $bmp = New-Object System.Drawing.Bitmap($w, $hh)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($rect.Left, $rect.Top, 0, 0, (New-Object System.Drawing.Size($w, $hh)))
    $g.Dispose()
}
else {
    Add-Type -AssemblyName System.Windows.Forms
    $b = [System.Windows.Forms.SystemInformation]::VirtualScreen
    $bmp = New-Object System.Drawing.Bitmap($b.Width, $b.Height)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($b.X, $b.Y, 0, 0, $bmp.Size)
    $g.Dispose()
}

$outFull = [System.IO.Path]::GetFullPath($Out)
$dir = Split-Path -Parent $outFull
if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
$bmp.Save($outFull, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Output "OUT=$outFull"
