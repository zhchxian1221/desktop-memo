# Desktop Memo Widget Launcher
# Usage: .\launch.ps1           -> launch widget (top-right corner)
#        .\launch.ps1 -Kill     -> close all memo widget windows
#        .\launch.ps1 -Refresh  -> close + re-launch for fresh reload

param([switch]$Kill, [switch]$Refresh)

$ErrorActionPreference = 'Continue'
$widgetDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$htmlPath  = Join-Path $widgetDir 'widget.html'
$fileUrl   = 'file:///' + ($htmlPath -replace '\\', '/').TrimStart('/')

# ----- Kill existing widget windows -----
$memoProcs = Get-Process -Name msedge -ErrorAction SilentlyContinue | Where-Object {
    $_.MainWindowTitle -match '事项追踪|MemoTracker'
}
if ($Kill) {
    foreach ($p in $memoProcs) { $p.CloseMainWindow() | Out-Null }
    Write-Host "Widget windows closed." -ForegroundColor Yellow
    return
}

if ($Refresh) {
    foreach ($p in $memoProcs) { $p.CloseMainWindow() | Out-Null }
    Start-Sleep -Seconds 1
}

# ----- Screen position (top-right corner) -----
Add-Type -AssemblyName System.Windows.Forms
$screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$widgetW = 420
$widgetH = 700
$margin  = 30
$x = $screen.Width  - $widgetW - $margin
$y = $margin

Write-Host "Desktop Memo Widget" -ForegroundColor Cyan
Write-Host "  Screen: $($screen.Width)x$($screen.Height)" -ForegroundColor Gray
Write-Host "  Widget: ($x, $y) ${widgetW}x${widgetH}" -ForegroundColor Gray

# ----- Launch Edge in app mode (no browser chrome) -----
$edgeArgs = @(
    "--app=$fileUrl",
    "--window-size=$widgetW,$widgetH",
    "--window-position=$x,$y",
    "--no-first-run",
    "--no-default-browser-check",
    "--disable-extensions",
    "--disable-sync"
)

Start-Process -FilePath 'msedge' -ArgumentList $edgeArgs

Write-Host "Launched! Close window or run .\launch.ps1 -Kill to exit" -ForegroundColor Green
Write-Host "Tip: Win+Ctrl+T (PowerToys) to toggle always-on-top" -ForegroundColor Gray
