<div align="center">

# GTA6 FOR WINDOWS

**Run the Xbox Series build of GTA6 on a Windows PC — native DX12, no streaming.**

[![Platform](https://img.shields.io/badge/platform-Windows%2010%2F11%20x64-0078D4?logo=windows)](#requirements)
[![GPU](https://img.shields.io/badge/GPU-D3D12%20%7C%20SM%206.6%20%7C%20Mesh%20Shader-ED8B00)](#requirements)
[![Runtime](https://img.shields.io/badge/runtime-victory%200.1.0-informational)](https://github.com/codec-d/cool_fox)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![Status](https://img.shields.io/badge/status-running-success)](#what-it-does-not-do)

[**中文文档**](README.zh-CN.md) · [English](#-install-in-four-steps) · [Install](docs/INSTALL.md) · [Changelog](CHANGELOG.md) · [Download](#download)

</div>

---

## Screenshots

<p align="center">
  <img src="docs/screens/shot1.jpg" width="32%" alt="Gameplay screenshot 1">
  <img src="docs/screens/shot2.jpg" width="32%" alt="Gameplay screenshot 2">
  <img src="docs/screens/shot3.jpg" width="32%" alt="Gameplay screenshot 3">
</p>

<p align="center">
  <img src="docs/gameplay.gif" width="72%" alt="Gameplay animation">
</p>

<p align="center">
  <em>In-game capture</em> &middot; <a href="docs/preview.mp4">watch the 10-second 960x600 video</a>
</p>

---

## What this is

A complete, tested installation procedure for running the **Xbox Series build of GTA6** on a Windows PC through the [`victory`](https://github.com/codec-d/cool_fox) runtime (v0.1.0).

`victory` is a **translation layer**, not an emulator and not cloud gaming. It maps the Xbox executable, rebinds its imports, translates DX12 calls and shaders (AMD gfx10 → DXIL), and provides HLE for audio, filesystem and networking. The game then drives **your own GPU** through native DirectX 12. Nothing is streamed from a server.

The figures in this guide were measured on a single machine and should be
read as an order of magnitude, not a promise. See
[Measured performance](#measured-performance) for the numbers and
[What it does not do](#what-it-does-not-do) for the limits.

---

## Install in four steps

### 1. Check your hardware

| Requirement | Minimum | How to check |
|---|---|---|
| OS | Windows 10/11 x64 | `[Environment]::OSVersion.VersionString` |
| CPU | **AVX2** (hard requirement) | `[Runtime.Intrinsics.X86.Avx2]::IsSupported` |
| GPU | **D3D12 + Shader Model 6.6 + Mesh Shaders** | See below |
| RAM | 32 GB or more | `Get-CimInstance Win32_ComputerSystem` |
| Disk | **208 GB free** | `Get-PSDrive` |
| Display | Any | — |

Run this one-liner to check everything:

```powershell
pwsh -File scripts\check-system.ps1
```

It reports AVX2, GPU name and driver, free disk space, and whether your GPU supports the required feature level.

### 2. Get the files

| Source | Link |
|---|---|
| **Video walkthrough + resources** | <https://www.youtube.com/watch?v=3e7Tk4pcrK8> |
| **Mirror** | <https://drive.google.com/file/d/1gEX8BIWtLV4Fh6JwRYss46KOJJd5VgY-/view?usp=drive_link> |

You must supply the game files yourself. This repository ships **no game data**.

### 3. Extract to the right layout

The launcher expects this exact structure — **208.6 GB total**:

```
E:\gta\Grand Theft Auto VI\
├── Game\                          ← 208.6 GB
│   ├── game_scarlett_master.exe      114.6 MB
│   ├── levels.rpf                     72.6 GB
│   ├── audio.rpf                      27.2 GB
│   ├── anim.rpf                        4.2 GB
│   ├── data.rpf                        459 MB
│   ├── gameos.xvd                      332 MB
│   ├── bink2scarlett.dll               0.2 MB
│   ├── libhttpclient.gdk.dll           0.9 MB
│   ├── xboxbvhbuilder.dll              0.8 MB
│   ├── amd_fidelityfx_loader_xbox.dll
│   ├── amd_fidelityfx_upscaler_xbox.dll
│   └── data\  pack\
│
└── Launcher\                      ← victory runtime
    ├── victory-3d-rtx-pareto-residency.exe   9.5 MB
    └── vcruntime140.dll
```

Every listed file must be present. A missing `title dll` prevents startup.

### 4. Launch

```powershell
cd "E:\gta\Grand Theft Auto VI\Launcher"

$env:VICTORY_GAME_DIR  = 'E:\gta\Grand Theft Auto VI\Game'
$env:VICTORY_CACHE_DIR = 'C:\gta6-cache'
$env:VICTORY_DATA_DIR  = 'C:\gta6-data'

.\victory-3d-rtx-pareto-residency.exe run `
  "E:\gta\Grand Theft Auto VI\Game\game_scarlett_master.exe" `
  --console series-x --execute
```

**The first launch takes about 10 minutes.** The game re-uploads roughly 24 GB of textures to VRAM on every start; this is the runtime's residency policy, not slow storage. Later launches with a warmed cache take about 2 minutes, and reach the in-world view in **47 seconds** at best.

Prefer a script that handles the details? Use the one in this repo:

```powershell
pwsh -File scripts\start-game.ps1
```

Full step-by-step with troubleshooting: **[docs/INSTALL.md](docs/INSTALL.md)**

---

## Download

| Item | Link |
|---|---|
| **Video + resources** | <https://www.youtube.com/watch?v=3e7Tk4pcrK8> |
| **Mirror** | <https://drive.google.com/file/d/1gEX8BIWtLV4Fh6JwRYss46KOJJd5VgY-/view?usp=drive_link> |
| **Graphics preset** | [`assets/settings.xml`](assets/settings.xml) |
| **Launcher script** | [`scripts/start-game.ps1`](scripts/start-game.ps1) |
| **System checker** | [`scripts/check-system.ps1`](scripts/check-system.ps1) |

---

## Measured performance

| Metric | Measured |
|---|---|
| Launches | Yes |
| Fastest to in-world | **47 s** |
| In-world fps (max quality) | **8.7 fps** |
| In-world fps (after tuning) | **15.6 fps** |
| Draws per frame | 3,300+ |
| Load time | 2 min warmed / 10 min cold |
| Resolution | Panel native |

### Where the time actually goes

An 83.5 ms frame breaks down as:

```
83.5 ms / frame
├── 31.4 ms   GPU rendering        ← 37%
├── 19.6 ms   upload copy          137.4 MB
├── 16.6 ms   copy-back            66.7 MB
└── 15.9 ms   other preparation
```

**The GPU is only 37%.** The rest is data movement. That is why graphics settings barely affect the frame rate: going from the lowest preset to the highest costs only **16% of the frame rate** (10.3 → 8.7 fps). Max the graphics out; you are not GPU-bound.

---

## What it does not do

Read this before installing, so the numbers are not a surprise:

- **8.7 fps is not a perfect port.** It runs, it plays, the image is correct — but the frame rate is far below 60.
- **About 7 of 10 launches freeze** at the first pipeline bind unless you clear the run-local pipeline cache first. The launcher script in `scripts/` does this for you.
- **208 GB of free disk space is mandatory.**
- **AVX2 and Mesh Shaders are hard requirements.** GTX 10-series and older will not work.
- **Every launch re-uploads 24 GB of textures.**

On this hardware the honest description is: *it runs, it plays, it looks right — accept a low frame rate and a fiddly startup.*

---

## Tuning

Every variable below came from measurement. Set them before launching:

```powershell
# Biggest measured wins
$env:VICTORY_TEXTURE_SAME      = '1'    # 10.2 -> 15.6 fps
$env:VICTORY_PIPELINE_WORKERS   = '16'   # dropped draws 911 -> 476

# Copy onto the card instead of through the CPU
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

# Texture upload
$env:VICTORY_TEXTURE_NO_WAIT   = '1'
$env:VICTORY_LEVELS_ON_DEMAND  = '1'
$env:VICTORY_TEXTURE_STAGE_MB  = '256'
$env:VICTORY_UPLOAD_AHEAD     = '1'

# Threads
$env:VICTORY_MAP_THREADS       = '16'
$env:VICTORY_LAND_THREADS      = '24'
$env:VICTORY_PROCESS_PRIORITY  = 'high'
```

---

## Graphics

The game's own settings live in `<VICTORY_DATA_DIR>\<title-id>\storage\settings\settings.xml`. On the test machine the title-id is `7952987A`.

**The game rewrites this file on exit**, so pin it before each launch. Ready-made preset: [`assets/settings.xml`](assets/settings.xml).

---

## Repository layout

```
GTA6-FOR-WINDOWS/
├── README.md                 ← you are here (English)
├── README.zh-CN.md           ← 中文
├── docs/
│   ├── INSTALL.md            ← detailed install, English
│   ├── INSTALL.zh-CN.md      ← 详细安装, 中文
│   ├── screens/              ← screenshots
│   └── preview.mp4           ← 10-second capture
├── scripts/
│   ├── start-game.ps1        ← launcher with cache clearing and pinning
│   └── check-system.ps1     ← hardware requirements check
├── assets/
│   └── settings.xml          ← tuned graphics preset
├── CHANGELOG.md
├── CONTRIBUTING.md
├── SECURITY.md
├── CODE_OF_CONDUCT.md
└── LICENSE
```

---

## Legal

This repository **describes a technical process only**. It contains and distributes **no game assets, no game data, no decryption keys, and no circumvention tools**.

- You need a **legitimately licensed copy** of the game files.
- The `victory` runtime is open source; its source is named in its own `README.txt`.
- Verify that your use complies with the law where you are and with the terms of the license you hold.

See [SECURITY.md](SECURITY.md) for the policy on reporting issues.

---

<div align="center">

**[中文文档](README.zh-CN.md)** · [Install](docs/INSTALL.md) · [Changelog](CHANGELOG.md) · [Contributing](CONTRIBUTING.md)

MIT licensed · Not affiliated with Rockstar Games or Take-Two Interactive

</div>


