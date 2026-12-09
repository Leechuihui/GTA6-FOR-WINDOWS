# Detailed Installation

[**中文**](INSTALL.zh-CN.md) · **English**

Step-by-step for running the Xbox Series build of GTA6 on Windows with the `victory` runtime, plus the problems that come up and how to get past them.

For a quick version see the [main README](../README.md).

---

## Contents

1. [Before you start](#1-before-you-start)
2. [Verify hardware](#2-verify-hardware)
3. [File layout](#3-file-layout)
4. [Environment](#4-environment)
5. [First launch](#5-first-launch)
6. [Subsequent launches](#6-subsequent-launches)
7. [Pipeline cache](#7-pipeline-cache)
8. [Warming pipelines](#8-warming-pipelines)
9. [Graphics setup](#9-graphics-setup)
10. [Troubleshooting](#10-troubleshooting)
11. [Reading the logs](#11-reading-the-logs)

---

## 1. Before you start

Things worth knowing before committing 208 GB of disk:

| Fact | Detail |
|---|---|
| Disk required | **208.6 GB**, stable (not temporary) |
| First launch | ~10 minutes |
| Later launches | ~2 minutes; 47 s best case to in-world |
| Expect | 8.7 fps at max quality, 15.6 fps tuned |
| Startup reliability | About 7 of 10 launches freeze unless the pipeline cache is cleared |

If those numbers are acceptable, continue.

---

## 2. Verify hardware

### Run the checker

```powershell
pwsh -File scripts\check-system.ps1
```

Example output on a machine that passes:

```
OS           Microsoft Windows NT 10.0.x
AVX2         True
GPU          <your GPU>
Driver       <your driver version>
Free disk    E: <free space> GB
Verdict      PASS
```

### Requirements in detail

**AVX2** — hard requirement. The runtime refuses to start without it:

```
this CPU does not support AVX2, which Xbox Series titles require
```

`VICTORY_SKIP_CPU_CHECK=1` bypasses this check. Only use it under CPU
emulation such as Intel SDE, where the host CPU genuinely does not expose
AVX2 to the guest. Do not use it to "try anyway" on real hardware.

**Direct3D 12 with Shader Model 6.6 and Mesh Shaders** — also hard. The
runtime builds host pipelines that require mesh shader support. GTX 10-series
and older do not have it:

```
a pipeline creation method that is not implemented:
the title goes without this pipeline
```

If you see that warning repeatedly, the GPU is below the requirement.

---

## 3. File layout

The launcher resolves paths from `VICTORY_GAME_DIR`. It expects the Xbox
package layout unchanged.

```
E:\gta\Grand Theft Auto VI\
├── Game\
│   ├── game_scarlett_master.exe          114.6 MB   the title executable
│   ├── levels.rpf                         72.6 GB   largest asset
│   ├── audio.rpf                          27.2 GB
│   ├── anim.rpf                            4.2 GB
│   ├── data.rpf                            459 MB
│   ├── gameos.xvd                          332 MB
│   ├── common.rpf                          6.3 MB
│   ├── bink2scarlett.dll                   0.2 MB   video decoding
│   ├── libhttpclient.gdk.dll               0.9 MB   networking
│   ├── xboxbvhbuilder.dll                  0.8 MB   BVH building
│   ├── amd_fidelityfx_loader_xbox.dll
│   ├── amd_fidelityfx_upscaler_xbox.dll              FSR upscaling
│   ├── appxmanifest.xml
│   └── data\  pack\
│
└── Launcher\
    ├── victory-3d-rtx-pareto-residency.exe  9.5 MB
    ├── vcruntime140.dll
    └── README.txt
```

### Verify the extract

```powershell
$g = 'E:\gta\Grand Theft Auto VI\Game'
$need = 'game_scarlett_master.exe','levels.rpf','audio.rpf','anim.rpf',
        'data.rpf','gameos.xvd','bink2scarlett.dll',
        'libhttpclient.gdk.dll','xboxbvhbuilder.dll'
foreach ($f in $need) {
    $p = Join-Path $g $f
    if (Test-Path $p) { "OK   $f" } else { "MISSING  $f" }
}
```

Every line must read `OK`. The launcher reports bound title DLLs at startup;
`0 missing` is the pass condition:

```
bound  game_scarlett_master.exe: 94 hle, 421 host, 72 title, 0 missing
```

---

## 4. Environment

Set these before launching. They are read once, at startup.

```powershell
$env:VICTORY_GAME_DIR  = 'E:\gta\Grand Theft Auto VI\Game'
$env:VICTORY_CACHE_DIR = 'C:\gta6-cache'   # any drive with ~250 GB free
$env:VICTORY_DATA_DIR  = 'C:\gta6-data'    # small; saves and settings
$env:VICTORY_LOG       = 'info'
```

`VICTORY_CACHE_DIR` holds the translated shader and pipeline caches. It grows
past 200 MB and, if you warm pipelines, past 250 MB. Put it on fast storage.
It must be **outside** the game folder.

`VICTORY_DATA_DIR` holds saves and `settings.xml`. Keep it separate so a
cache wipe does not lose progress.

### Console model

`--console` selects the emulated device tier:

| Value | Effect |
|---|---|
| `series-s` | Lower quality tier, smaller memory budgets |
| `series-x` | Higher quality tier, **recommended** |

Both work. `series-x` looks better and measured only slightly slower.

---

## 5. First launch

```powershell
cd "E:\gta\Grand Theft Auto VI\Launcher"

.\victory-3d-rtx-pareto-residency.exe run `
  "E:\gta\Grand Theft Auto VI\Game\game_scarlett_master.exe" `
  --console series-x --execute
```

### What happens, and how long

| Phase | Time | What you see |
|---|---|---|
| Process start, PE mapping | seconds | Console text: title id, storage, bound DLLs |
| Shader translation | 1-3 min first time | `shader translated stage=...` lines |
| Texture upload (~24 GB) | 5-8 min cold | `textures picked by index: N uploaded` |
| Menu | ~30 s | A window appears, ~10 draws/frame |
| Into the world | 47 s-85 s | Draws jump past 400, then to 3,000+ |

**A black frame and a long pause are normal.** The logo sequence alone takes
about 30 seconds.

### Do not kill it

If the console stops printing but the process is alive, it is usually
uploading textures. Give it ten minutes before assuming a hang. A real hang
is recognisable from `crashes.log` (see section 11).

---

## 6. Subsequent launches

With the caches warm, startup is roughly two minutes. Reach the in-world view
in about 47 seconds.

The one thing to do every time — clear the run-local pipeline cache:

```powershell
$cache = "$env:VICTORY_CACHE_DIR\pipelines"
Remove-Item "$cache\host-pipelines.bin",`
            "$cache\early-pipelines.txt",`
            "$cache\slow-pipelines.txt" -Force -ErrorAction SilentlyContinue
```

`scripts/start-game.ps1` does this, pins the graphics settings, and launches.
Use it unless you want the raw command.

---

## 7. Pipeline cache

The runtime keeps three kinds of files under `VICTORY_CACHE_DIR\pipelines\`:

| File | Size | Keep? |
|---|---|---|
| `known-shaders.bin` | ~198 MB | **Yes** — costs hours to rebuild |
| `known-pipelines.bin` | ~50 MB | **Yes** — costs hours to rebuild |
| `host-pipelines.bin` | ~200 KB | No — per-run, goes stale |
| `early-pipelines.txt` | ~70 KB | No — per-run, goes stale |
| `slow-pipelines.txt` | ~1 KB | No — per-run, goes stale |

The per-run files record the host pipeline library for the last session. When
the driver or translator changes, or when the previous session ended badly,
that library is invalid and the title freezes at its first pipeline bind.

Symptoms of a stale per-run cache:

- The window never appears, process exits
- Process stays alive but the log stops mid-pipeline
- `crashes.log` records `GPU device removed (0x887A0006)`

Deleting the three small files fixes it. It costs a few seconds of recompiles,
not hours — the expensive caches are the two big ones, which you keep.

---

## 8. Warming pipelines

Translation of shaders is unavoidable once, but pipeline compilation can be
front-loaded. Measured on the test machine:

```
83,357 pipelines known
190 seconds to warm all of them
12,563 produced a host pipeline
```

### Two-phase warm

**Phase 1 — record what the title builds.** Run once with booking enabled,
play for a few minutes, exit:

```powershell
$env:VICTORY_PIPELINE_BOOK = '1'
# launch and play, then exit
```

This writes `known-shaders.bin` and `known-pipelines.bin`.

**Phase 2 — compile them all.**

```powershell
$env:VICTORY_GAME_DIR  = 'E:\gta\Grand Theft Auto VI\Game'
$env:VICTORY_CACHE_DIR = 'C:\gta6-cache'
$env:VICTORY_DATA_DIR  = 'C:\gta6-data'

.\victory-3d-rtx-pareto-residency.exe warm
```

Options:

| Flag | Effect |
|---|---|
| `--jobs N` | Processes at once (default: two thirds of logical cores) |
| `--limit N` | At most N pipelines |
| `--again` | Also redo ones made before |
| `--used` | Only pipelines earlier runs actually drew with |

It resumes where it stopped, so interruption is safe.

**Effect:** dropped draws per frame fall from about 911 to about 476. That is
the single largest reduction in per-frame work available without touching
the engine.

---

## 9. Graphics setup

Settings live at:

```
<VICTORY_DATA_DIR>\<title-id>\storage\settings\settings.xml
```

`<title-id>` is printed at startup as `title  7952987A, storage ...`.

Copy the ready preset:

```powershell
Copy-Item assets\settings.xml `
  "C:\gta6-data\7952987A\storage\settings\settings.xml" -Force
```

The game rewrites this file on exit, so pin it before every launch. Values
and their meaning are documented in the [main README](../README.md#graphics).

Because the GPU is only 37% of frame time, raising these costs little. The
measured difference between the lowest and highest preset is 10.3 vs 8.7 fps.

---

## 10. Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Window never appears, exits | Stale per-run pipeline cache | Delete the three small files (§7) |
| Process alive, log stops | Same | Same |
| `device removed (0x887A0006)` | GPU stopped responding | Same; check `crashes.log` |
| `0x887A0004` | Unsupported device interface | GPU below requirement |
| Hundreds of draws dropped | Pipelines not warmed | Run `warm` (§8) |
| Loading takes > 10 min | No texture cache | Keep `VICTORY_CACHE_DIR`; do not wipe it |
| Black screen persists | Still uploading | Wait; check the log for upload counts |
| Then exits with `-1` | The title ended itself | Check `crashes.log` for the reason |
| Resolution looks scaled | Wrong display mode | `VICTORY_DISPLAY_MODE=<panel native>` |
| Stutter every few seconds | Memory pressure | Lower `VICTORY_CARD_BUFFERS_MB` |

### Resolution

```powershell
$env:VICTORY_DISPLAY_MODE = '<panel native>'   # e.g. 1920x1080, 2560x1440
```

Setting it to the panel's native resolution gives the sharpest image and the
least copy volume. A mode the host cannot actually present can make the title
ask for something unavailable, so prefer the panel's own size.

---

## 11. Reading the logs

Logs go to stderr. Keep them:

```powershell
.\victory-3d-rtx-pareto-residency.exe run ... 2> run.log
```

### Frames

```
12.0 fps, 83.5 ms/frame (45.5 preparing: copies 19.6 ms 137.4 MB,
textures 2.8 ms 23.4 MB; 31.4 on the GPU; 16.6 copying back 66.7 MB),
3342 draws/frame, dropped 911 without a host pipeline
```

Read it as: 3342 draws issued, 911 skipped because their pipeline was not
ready, 31.4 ms spent on the GPU out of 83.5 ms total.

The number worth watching is `dropped`. If it stays in the hundreds after
warming, run `warm --again`.

### Crashes

```
<VICTORY_DATA_DIR>\<title-id>\crashes.log
```

```powershell
Get-Content "C:\gta6-data\7952987A\crashes.log" -Tail 20
```

Typical entries:

```
host GPU failure: host GPU device removed after 1 submissions sent ahead
(0x887A0004); device removed: GPU not responding to more commands (0x887A0006)
```

That combination almost always means the per-run pipeline cache (§7).

---

## Appendix: environment reference

| Variable | Purpose | Value used here |
|---|---|---|
| `VICTORY_GAME_DIR` | Title package root | `...\Game` |
| `VICTORY_CACHE_DIR` | Shader and pipeline caches | separate drive |
| `VICTORY_DATA_DIR` | Saves and settings | separate drive |
| `VICTORY_LOG` | Log level | `info` |
| `VICTORY_DISPLAY_MODE` | Mode reported to the title | your panel size |
| `VICTORY_TEXTURE_SAME` | Skip redundant uploads | `1` (10.2→15.6 fps) |
| `VICTORY_PIPELINE_WORKERS` | Pipeline compile threads | `16` |
| `VICTORY_PIPELINE_BOOK` | Record pipelines for `warm` | `1` once |
| `VICTORY_TEXTURE_NO_WAIT` | Do not wait for VRAM to settle | `1` |
| `VICTORY_PROCESS_PRIORITY` | Process priority | `high` |
| `VICTORY_SKIP_CPU_CHECK` | Bypass AVX2 check | do not set |

