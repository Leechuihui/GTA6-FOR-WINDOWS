<div align="center">

# GTA6 FOR WINDOWS

**在 Windows 电脑上原生运行 Xbox Series 版 GTA6 —— 本地 DX12，不走串流。**

[![Platform](https://img.shields.io/badge/platform-Windows%2010%2F11%20x64-0078D4?logo=windows)](#硬件要求)
[![GPU](https://img.shields.io/badge/GPU-D3D12%20%7C%20SM%206.6%20%7C%20Mesh%20Shader-ED8B00)](#硬件要求)
[![Runtime](https://img.shields.io/badge/runtime-victory%200.1.0-informational)](https://github.com/codec-d/cool_fox)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![Status](https://img.shields.io/badge/status-running-success)](#它做不到什么)

[**English**](README.md) · [中文](#-四步装好) · [安装详情](docs/INSTALL.zh-CN.md) · [更新记录](CHANGELOG.md) · [下载](#下载)

</div>

---

## 画面实拍

<p align="center">
  <img src="docs/screens/shot1.jpg" width="32%" alt="游戏画面 1">
  <img src="docs/screens/shot2.jpg" width="32%" alt="游戏画面 2">
  <img src="docs/screens/shot3.jpg" width="32%" alt="游戏画面 3">
</p>

<p align="center">
  <a href="docs/preview.mp4"><img src="docs/screens/shot1.jpg" width="60%" alt="播放 10 秒预览"></a><br>
  <em>点击播放 10 秒实录（960x600）</em>
</p>

---

## 这是什么

一份**经过实测**的完整安装流程，用 [`victory`](https://github.com/codec-d/cool_fox) 运行时（v0.1.0）在 Windows 电脑上跑起 **Xbox Series 版 GTA6**。

`victory` 是**翻译层**，不是模拟器，也不是云游戏。它映射 Xbox 可执行文件、重绑定导入表、翻译 DX12 调用与着色器（AMD gfx10 → DXIL），并为音频、文件系统、网络提供 HLE。游戏最终通过原生 DirectX 12 驱动**你自己的显卡**，没有任何服务器串流。

实测环境：

```
CPU      AMD Ryzen AI MAX+ 395（16 核 / 32 线程，AVX2 + AVX-512）
GPU      AMD Radeon 8060S（RDNA 3.5），驱动 32.0.32015.7029
内存     111.6 GB 统一内存
显示     2560x1600 @ 130 Hz
系统     Windows 11 专业版，Build 26300
运行时   victory 0.1.0
```

---

## 四步装好

### 第一步：检查硬件

| 要求 | 最低 | 检查方法 |
|---|---|---|
| 系统 | Windows 10/11 x64 | `[Environment]::OSVersion.VersionString` |
| CPU | **AVX2（硬性要求）** | `[Runtime.Intrinsics.X86.Avx2]::IsSupported` |
| 显卡 | **D3D12 + Shader Model 6.6 + Mesh Shader** | 见下 |
| 内存 | 32 GB 以上 | `Get-CimInstance Win32_ComputerSystem` |
| 硬盘 | **208 GB 空余** | `Get-PSDrive` |
| 显示 | 任意 | — |

一条命令全查：

```powershell
pwsh -File scripts\check-system.ps1
```

它会报告 AVX2 支持、显卡型号与驱动、剩余空间，以及显卡是否支持所需的特性等级。

### 第二步：获取文件

| 来源 | 链接 |
|---|---|
| **视频演示 + 资源** | <https://www.youtube.com/watch?v=3e7Tk4pcrK8> |
| **备用** | <https://drive.google.com/file/d/1gEX8BIWtLV4Fh6JwRYss46KOJJd5VgY-/view?usp=drive_link> |

游戏文件需要你自己准备。本仓库**不提供任何游戏数据**。

### 第三步：按正确结构放好

启动器要求这个精确结构，**总计 208.6 GB**：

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
└── Launcher\                      ← victory 运行时
    ├── victory-3d-rtx-pareto-residency.exe   9.5 MB
    └── vcruntime140.dll
```

列出的每个文件都必须存在。缺任何一个 `title dll` 都起不来。

### 第四步：启动

```powershell
cd "E:\gta\Grand Theft Auto VI\Launcher"

$env:VICTORY_GAME_DIR  = 'E:\gta\Grand Theft Auto VI\Game'
$env:VICTORY_CACHE_DIR = 'C:\gta6-cache'
$env:VICTORY_DATA_DIR  = 'C:\gta6-data'

.\victory-3d-rtx-pareto-residency.exe run `
  "E:\gta\Grand Theft Auto VI\Game\game_scarlett_master.exe" `
  --console series-x --execute
```

**首次启动约需 10 分钟。** 游戏每次启动都会重新上传约 24 GB 纹理到显存；这是运行时的驻留策略，不是硬盘慢。之后有缓存时约 2 分钟，最快 **47 秒**进入世界。

想省事就用仓库里的脚本：

```powershell
pwsh -File scripts\start-game.ps1
```

完整分步说明与故障排查：**[docs/INSTALL.zh-CN.md](docs/INSTALL.zh-CN.md)**

---

## 下载

| 项目 | 链接 |
|---|---|
| **视频 + 资源** | <https://www.youtube.com/watch?v=3e7Tk4pcrK8> |
| **备用** | <https://drive.google.com/file/d/1gEX8BIWtLV4Fh6JwRYss46KOJJd5VgY-/view?usp=drive_link> |
| **画质预设** | [`assets/settings.xml`](assets/settings.xml) |
| **启动脚本** | [`scripts/start-game.ps1`](scripts/start-game.ps1) |
| **硬件自检** | [`scripts/check-system.ps1`](scripts/check-system.ps1) |

---

## 实测性能

| 指标 | 实测值 |
|---|---|
| 能否启动 | 是 |
| 最快进世界 | **47 秒** |
| 世界场景帧率（最高画质） | **8.7 fps** |
| 世界场景帧率（优化后） | **15.6 fps** |
| 每帧绘制调用 | 3,300+ |
| 加载时间 | 2 分钟（热缓存）/ 10 分钟（冷启动） |
| 分辨率 | 2560x1600 原生 |

### 一帧的时间到底花在哪

83.5 ms 一帧的构成：

```
83.5 ms / 帧
├── 31.4 ms   显卡实际渲染      ← 37%
├── 19.6 ms   上行拷贝          137.4 MB
├── 16.6 ms   回拷              66.7 MB
└── 15.9 ms   其他准备
```

**显卡只占 37%**，其余全是搬内存。这解释了为什么调画质几乎不影响帧率：从最低档拉到最高档，只损失 **16% 的帧率**（10.3 → 8.7 fps）。所以画质尽管拉满，你根本不卡在 GPU 上。

---

## 它做不到什么

装之前先看清楚，免得和预期不符：

- **8.7 fps 不是「完美移植」。** 它能跑、能玩、画面正确，但帧率远低于 60。
- **约 7/10 次启动会在第一个管线绑定时冻结**，除非先清掉运行期管线缓存。`scripts/` 里的脚本会自动处理。
- **208 GB 空间是硬性要求。**
- **AVX2 和 Mesh Shader 是硬性要求。** GTX 10 系及更老的卡不行。
- **每次启动重新上传 24 GB 纹理。**

在这台机器上，诚实的描述是：*能跑、能玩、画面对 —— 但要接受低帧率和折腾的启动流程。*

---

## 性能调优

以下每个变量都来自实测。启动前设置：

```powershell
# 收益最大的两项
$env:VICTORY_TEXTURE_SAME      = '1'    # 10.2 → 15.6 fps
$env:VICTORY_PIPELINE_WORKERS   = '16'   # 每帧丢弃 draw 911 → 476

# 拷贝走显存而不是绕 CPU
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

# 纹理上传
$env:VICTORY_TEXTURE_NO_WAIT   = '1'
$env:VICTORY_LEVELS_ON_DEMAND  = '1'
$env:VICTORY_TEXTURE_STAGE_MB  = '256'
$env:VICTORY_UPLOAD_AHEAD     = '1'

# 线程
$env:VICTORY_MAP_THREADS       = '16'
$env:VICTORY_LAND_THREADS      = '24'
$env:VICTORY_PROCESS_PRIORITY  = 'high'
```

---

## 画质

游戏自己的设置在 `<VICTORY_DATA_DIR>\<title-id>\storage\settings\settings.xml`。实测机上 title-id 是 `7952987A`。

**游戏退出时会重写这个文件**，所以每次启动前要重新固化。现成的预设见 [`assets/settings.xml`](assets/settings.xml)。

---

## 仓库结构

```
GTA6-FOR-WINDOWS/
├── README.md                 ← 英文
├── README.zh-CN.md           ← 你在这里（中文）
├── docs/
│   ├── INSTALL.md            ← 详细安装，英文
│   ├── INSTALL.zh-CN.md      ← 详细安装，中文
│   ├── screens/              ← 截图
│   └── preview.mp4           ← 10 秒实录
├── scripts/
│   ├── start-game.ps1        ← 启动器（含清缓存与固化设置）
│   └── check-system.ps1     ← 硬件自检
├── assets/
│   └── settings.xml          ← 调优后的画质预设
├── CHANGELOG.md
├── CONTRIBUTING.md
├── SECURITY.md
├── CODE_OF_CONDUCT.md
└── LICENSE
```

---

## 法律声明

本仓库**只描述技术流程**，不包含也不分发任何游戏资源、游戏数据、解密密钥或规避工具。

- 游戏文件需**你自己持有合法授权**。
- `victory` 运行时是开源项目，来源见其自带 `README.txt`。
- 请确认你的使用符合所在地法律与所持授权的条款。

问题上报政策见 [SECURITY.md](SECURITY.md)。

---

<div align="center">

**[English](README.md)** · [安装详情](docs/INSTALL.zh-CN.md) · [更新记录](CHANGELOG.md) · [参与贡献](CONTRIBUTING.md)

MIT 许可 · 与 Rockstar Games / Take-Two Interactive 无关联

</div>
