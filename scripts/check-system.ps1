<#
  GTA6 FOR WINDOWS — system checker

  Reports whether this machine meets the requirements for running the
  Xbox Series build of GTA6 through the victory runtime.

  Usage:
    pwsh -File scripts\check-system.ps1
    pwsh -File scripts\check-system.ps1 -GameDir 'E:\gta\Grand Theft Auto VI\Game'
#>
param(
    [string]$GameDir = 'E:\gta\Grand Theft Auto VI\Game',
    [int]$RequiredFreeGB = 208
)

$ErrorActionPreference = 'Continue'

function Line($label, $value, $ok) {
    $mark = if ($ok -eq $null) { '  ' } elseif ($ok) { 'OK' } else { '!!' }
    '{0}  {1,-14} {2}' -f $mark, $label, $value
}

$fail = 0

Write-Host ''
Write-Host 'GTA6 FOR WINDOWS - system check' -ForegroundColor Cyan
Write-Host ('=' * 52)
Write-Host ''

# ---------------- OS --------------
$os = [System.Environment]::OSVersion
$osOk = $os.Platform -eq 'Win32NT' -and $os.Version.Major -ge 10
Line 'OS' "$($os.VersionString) (build $($os.Version.Build))" $osOk
if (-not $osOk) { $fail++ }

# ---------------- CPU / AVX2 --------------
$cpu = (Get-CimInstance Win32_Processor -EA SilentlyContinue | Select-Object -First 1).Name
$avx2 = [System.Runtime.Intrinsics.X86.Avx2]::IsSupported
Line 'CPU' $cpu $null
if ($avx2) {
    Line 'AVX2' 'supported' $true
} else {
    Line 'AVX2' 'NOT supported - the runtime will refuse to start' $false
    $fail++
}

# AVX-512 is optional, mentioned because it helps shader translation
if ([System.Runtime.Intrinsics.X86.Avx512F]::IsSupported) {
    Line 'AVX-512' 'supported (optional)' $true
}

# ---------------- GPU --------------
$gpu = Get-CimInstance Win32_VideoController -EA SilentlyContinue |
       Where-Object { $_.Name -notmatch 'Remote|Basic|Virtual' } |
       Select-Object -First 1
if ($gpu) {
    Line 'GPU' $gpu.Name $null
    Line 'Driver' $gpu.DriverVersion $null
    $res = if ($gpu.CurrentHorizontalResolution) {
        "$($gpu.CurrentHorizontalResolution)x$($gpu.CurrentVerticalResolution) @ $($gpu.CurrentRefreshRate) Hz"
    } else { 'n/a' }
    Line 'Display' $res $null
} else {
    Line 'GPU' 'no display adapter found' $false
    $fail++
}

# Mesh shader capability cannot be queried from PowerShell without D3D12
# interop, so it is reported as unverified with the consequence spelled out.
Line 'Mesh Shader' 'not queryable here - required, see note below' $null

# ---------------- RAM --------------
$ramGB = $null
try {
    $cs = Get-CimInstance Win32_ComputerSystem -EA SilentlyContinue
    if ($cs -and $cs.TotalPhysicalMemory) {
        $ramGB = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
    }
} catch { }
if ($ramGB) {
    $ramOk = $ramGB -ge 32
    Line 'RAM' "$ramGB GB" $ramOk
    if (-not $ramOk) { $fail++ }
} else {
    Line 'RAM' 'could not read' $null
}

# ---------------- Disk --------------
$drive = $null
if ($GameDir -match '^([A-Za-z]):') { $drive = $Matches[1].ToUpper() }
if (-not $drive) { $drive = (Get-Item $env:USERPROFILE).PSDrive.Name }

$freeGB = $null
try {
    $d = Get-PSDrive -Name $drive -EA SilentlyContinue
    if ($d -and $d.Free) { $freeGB = [math]::Round($d.Free / 1GB, 1) }
} catch { }

if ($freeGB) {
    $diskOk = $freeGB -ge $RequiredFreeGB
    Line 'Free disk' ("{0}: {1} GB free (need {2} GB)" -f $drive, $freeGB, $RequiredFreeGB) $diskOk
    if (-not $diskOk) { $fail++ }
} else {
    Line 'Free disk' "could not read drive $drive" $null
}

# ---------------- Game files --------------
if (Test-Path $GameDir) {
    $need = @(
        'game_scarlett_master.exe','levels.rpf','audio.rpf','anim.rpf',
        'data.rpf','gameos.xvd','bink2scarlett.dll',
        'libhttpclient.gdk.dll','xboxbvhbuilder.dll'
    )
    $missing = @($need | Where-Object { -not (Test-Path (Join-Path $GameDir $_)) })
    $sizeGB = $null
    try {
        $sum = (Get-ChildItem $GameDir -Recurse -File -EA SilentlyContinue |
                Measure-Object Length -Sum).Sum
        if ($sum) { $sizeGB = [math]::Round($sum / 1GB, 1) }
    } catch { }

    if ($missing.Count -eq 0) {
        Line 'Game files' "complete" $true
        if ($sizeGB) { Line 'Game size' "$sizeGB GB" $null }
    } else {
        Line 'Game files' ("missing: " + ($missing -join ', ')) $false
        $fail++
    }
} else {
    Line 'Game files' "not found at $GameDir" $null
}

# ---------------- verdict --------------
Write-Host ''
Write-Host ('=' * 52)
if ($fail -eq 0) {
    Write-Host 'Verdict: PASS - hardware meets the requirements.' -ForegroundColor Green
    Write-Host ''
    Write-Host 'Next: see docs/INSTALL.md section 3 for the exact file layout,'
    Write-Host 'then run scripts\start-game.ps1'
} else {
    Write-Host ("Verdict: FAIL - {0} check(s) did not pass (marked !! above)." -f $fail) -ForegroundColor Red
}
Write-Host ''
Write-Host 'Note on Mesh Shaders:'
Write-Host '  The runtime needs D3D12 with Shader Model 6.6 and mesh shader support.'
Write-Host '  PowerShell cannot query this feature level. If startup logs repeat'
Write-Host '  "a pipeline creation method that is not implemented", the GPU is below'
Write-Host '  the requirement. GTX 10-series and older do not support mesh shaders.'
Write-Host ''

exit $fail
