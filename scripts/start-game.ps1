<#
  GTA6 FOR WINDOWS — launcher

  Does the three things a raw command does not:
    1. clears the run-local pipeline cache, which otherwise freezes the
       title at its first pipeline bind on roughly 7 of 10 launches
    2. pins the graphics settings the game rewrites on every exit
    3. brings the game window to the foreground once it appears

  Usage:
    pwsh -File scripts\start-game.ps1
    pwsh -File scripts\start-game.ps1 -Console series-s
    pwsh -File scripts\start-game.ps1 -NoPin      # leave settings alone
    pwsh -File scripts\start-game.ps1 -OnlyCache  # just clear, do not launch
#>
param(
    [ValidateSet('series-x','series-s')]
    [string]$Console = 'series-x',

    [string]$GameDir  = 'E:\gta\Grand Theft Auto VI\Game',
    [string]$Launcher = 'E:\gta\Grand Theft Auto VI\Launcher',
    # IMPORTANT: point these at the directories that already hold your saves.
    # A fresh directory makes the game behave like a clean install — no
    # profile, no progress. The script warns below if it finds no saves.
    [string]$CacheDir = "$PSScriptRoot\..\gta6-cache",
    [string]$DataDir  = "$PSScriptRoot\..\gta6-data",
    [string]$Mode     = '',   # empty = let the runtime pick; set your panel size e.g. 1920x1080

    [switch]$NoPin,
    [switch]$OnlyCache
)

$ErrorActionPreference = 'Stop'

$Exe    = Join-Path $Launcher 'victory-3d-rtx-pareto-residency.exe'
$GameExe = Join-Path $GameDir 'game_scarlett_master.exe'

# ---------------- validate ----------------
if (-not (Test-Path $GameExe))  { Write-Host "game exe not found: $GameExe" -ForegroundColor Red; exit 1 }
if (-not (Test-Path $Exe))      { Write-Host "launcher not found: $Exe" -ForegroundColor Red; exit 1 }

$dataExisted = Test-Path $DataDir
foreach ($d in $CacheDir, $DataDir) {
    if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
}

# ---------------- save sanity check ----------------
# An empty or brand-new data directory makes the game start as a clean
# install: no profile to pick, no progress. That is a data path problem, not
# a bug in the game, so say so before launching rather than after.
$saveRoot = Get-ChildItem $DataDir -Recurse -Directory -Filter 'saves' -EA SilentlyContinue |
            Select-Object -First 1
$saveCount = 0
if ($saveRoot) {
    $saveCount = @(Get-ChildItem $saveRoot.FullName -Recurse -File -EA SilentlyContinue).Count
}

if (-not $dataExisted) {
    Write-Host ''
    Write-Host 'WARNING: the data directory did not exist and was just created:' -ForegroundColor Yellow
    Write-Host ("  " + $DataDir) -ForegroundColor Yellow
    Write-Host 'The game will start as a clean install with no profile.' -ForegroundColor Yellow
    Write-Host 'If you already have saves, point -DataDir at them instead.' -ForegroundColor Yellow
    Write-Host ''
} elseif ($saveCount -eq 0) {
    Write-Host ''
    Write-Host 'WARNING: no save files found under the data directory:' -ForegroundColor Yellow
    Write-Host ("  " + $DataDir) -ForegroundColor Yellow
    Write-Host 'The game will start as a clean install with no profile.' -ForegroundColor Yellow
    Write-Host ''
} else {
    Write-Host ("saves found: {0} files under {1}" -f $saveCount, $saveRoot.FullName) -ForegroundColor DarkGray
}

# ---------------- 1. clear the volatile pipeline cache ----------------
$pipe = Join-Path $CacheDir 'pipelines'
foreach ($f in 'host-pipelines.bin', 'early-pipelines.txt', 'slow-pipelines.txt') {
    $p = Join-Path $pipe $f
    if (Test-Path $p) { Remove-Item $p -Force -ErrorAction SilentlyContinue }
}
Write-Host 'cleared run-local pipeline cache' -ForegroundColor DarkGray
Write-Host '  (known-shaders.bin and known-pipelines.bin kept)' -ForegroundColor DarkGray

if ($OnlyCache) { exit 0 }

# ---------------- 2. pin settings the game rewrites ----------------
if (-not $NoPin) {
    $settings = Get-ChildItem $DataDir -Recurse -Filter 'settings.xml' -EA SilentlyContinue |
                Where-Object { $_.FullName -match 'storage\\settings' } |
                Select-Object -First 1

    if ($settings) {
        $c = Get-Content $settings.FullName -Raw
        $c = $c -replace '<graphicsQualityPreset value="[^"]*" />', '<graphicsQualityPreset value="2.000000" />'
        $c = $c -replace '<anisotropicFiltering value="[^"]*" />',  '<anisotropicFiltering value="16" />'
        $c = $c -replace '<desiredFPS value="[^"]*" />',            '<desiredFPS value="0" />'
        $c = $c -replace '<frameRateLimit value="[^"]*" />',        '<frameRateLimit value="0" />'
        $c = $c -replace '<vSync value="[^"]*" />',                 '<vSync value="0" />'
        Set-Content $settings.FullName $c -Encoding UTF8
        Write-Host ('pinned settings: ' + $settings.FullName) -ForegroundColor DarkGray
    } else {
        Write-Host 'settings.xml not found yet (first launch creates it)' -ForegroundColor DarkGray
    }
}

# ---------------- 3. environment ----------------
$env:VICTORY_GAME_DIR  = $GameDir
$env:VICTORY_CACHE_DIR = (Resolve-Path $CacheDir).Path
$env:VICTORY_DATA_DIR  = (Resolve-Path $DataDir).Path
$env:VICTORY_LOG       = 'info'
if ($Mode) { $env:VICTORY_DISPLAY_MODE = $Mode }

# measured wins
$env:VICTORY_TEXTURE_SAME      = '1'
$env:VICTORY_PIPELINE_WORKERS  = '16'

# copies onto the card instead of through the CPU
$env:VICTORY_COPY_BESIDE      = '1'
$env:VICTORY_STORE_BESIDE     = '1'
$env:VICTORY_HEAP_SYNC        = '0'
$env:VICTORY_DIRECT_WRITES    = '1'
$env:VICTORY_WIDE_MERGE       = '1'
$env:VICTORY_WIDE_FILLS       = '1'
$env:VICTORY_CUT_WRITES       = '1'
$env:VICTORY_COPIES_IN_PLACE  = '1'
$env:VICTORY_JOIN_LIST        = '16'
$env:VICTORY_RELAY            = '2'
$env:VICTORY_RELAY_COPY       = '1'
$env:VICTORY_WIDE_BACK        = '1'

# texture upload
$env:VICTORY_TEXTURE_NO_WAIT   = '1'
$env:VICTORY_LEVELS_ON_DEMAND  = '1'
$env:VICTORY_TEXTURE_STAGE_MB  = '256'
$env:VICTORY_UPLOAD_AHEAD     = '1'

# threads
$env:VICTORY_MAP_THREADS       = '16'
$env:VICTORY_LAND_THREADS      = '24'
$env:VICTORY_PROCESS_PRIORITY  = 'high'

# ---------------- 4. launch ----------------
$logDir = Join-Path $CacheDir '..\gta6-logs'
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$outLog = Join-Path $logDir 'launch.out.log'
$errLog = Join-Path $logDir 'launch.err.log'

Write-Host ''
$modeText = if ($Mode) { $Mode } else { 'panel default' }
Write-Host ("console={0}  mode={1}" -f $Console, $modeText) -ForegroundColor Cyan
Write-Host 'First launch takes about 10 minutes; it is uploading ~24 GB of textures.'
Write-Host 'Later launches take about 2 minutes.'
Write-Host ''

$proc = Start-Process -FilePath $Exe -WorkingDirectory $Launcher -PassThru `
    -ArgumentList ('run "' + $GameExe + '" --console ' + $Console + ' --execute') `
    -RedirectStandardOutput $outLog -RedirectStandardError $errLog

Write-Host ("launched, pid {0}" -f $proc.Id) -ForegroundColor DarkGray
Write-Host ("logs: {0}" -f $errLog) -ForegroundColor DarkGray

# ---------------- 5. raise the window when it appears ----------------
if (-not ('FgWin' -as [type])) {
    Add-Type @"
using System;
using System.Text;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public class FgWin {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool f);
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr l);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  public static List<IntPtr> Found = new List<IntPtr>();
  public static int WantPid;
  public static bool Cb(IntPtr h, IntPtr l) {
    uint pid; GetWindowThreadProcessId(h, out pid);
    if (WantPid != 0 && pid != (uint)WantPid) return true;
    var cn = new StringBuilder(256); GetClassName(h, cn, 256);
    if (cn.ToString() == "sgaWindowClass" && IsWindowVisible(h)) Found.Add(h);
    return true;
  }
  public static IntPtr FindGameWindow(int pid) {
    Found.Clear(); WantPid = pid;
    EnumWindows(new EnumProc(Cb), IntPtr.Zero);
    return Found.Count > 0 ? Found[0] : IntPtr.Zero;
  }
  public static bool Raise(IntPtr h) {
    if (h == IntPtr.Zero) return false;
    if (IsIconic(h)) { ShowWindow(h, 9); }
    uint fg; GetWindowThreadProcessId(GetForegroundWindow(), out fg);
    uint cur = GetCurrentThreadId();
    bool attached = false;
    if (fg != cur) attached = AttachThreadInput(fg, cur, true);
    BringWindowToTop(h);
    SetForegroundWindow(h);
    if (attached) AttachThreadInput(fg, cur, false);
    return GetForegroundWindow() == h;
  }
}
"@
}

$deadline = (Get-Date).AddSeconds(240)
$raised = $false
while ((Get-Date) -lt $deadline) {
    Start-Sleep -Milliseconds 500
    $proc.Refresh()
    if ($proc.HasExited) { break }

    $h = [FgWin]::FindGameWindow($proc.Id)
    if ($h -ne [IntPtr]::Zero) {
        if ([FgWin]::Raise($h)) {
            Write-Host 'game window is up and focused' -ForegroundColor Green
            $raised = $true
            break
        }
    }
}

if (-not $raised) {
    if ($proc.HasExited) {
        Write-Host ("the process exited with code {0}" -f $proc.ExitCode) -ForegroundColor Yellow
        Write-Host ("check {0}" -f $errLog) -ForegroundColor Yellow
    } else {
        Write-Host 'still starting - the window may appear soon; check the log' -ForegroundColor Yellow
    }
}

Write-Host ''
Write-Host 'You can close this window; the game keeps running.' -ForegroundColor DarkGray

