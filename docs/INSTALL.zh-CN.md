# 详细安装说明

**中文** · [English](INSTALL.md)

用 `victory` 运行时在 Windows 上跑起 Xbox Series 版 GTA6 的完整分步说明，以及过程中会遇到的问题和绕开的方法。

快速版见 [主 README](../README.zh-CN.md)。

---

## 目录

1. [开始之前](#1-开始之前)
2. [验证硬件](#2-验证硬件)
3. [文件结构](#3-文件结构)
4. [环境变量](#4-环境变量)
5. [首次启动](#5-首次启动)
6. [后续启动](#6-后续启动)
7. [管线缓存](#7-管线缓存)
8. [预热管线](#8-预热管线)
9. [画质设置](#9-画质设置)
10. [故障排查](#10-故障排查)
11. [看懂日志](#11-看懂日志)

---

## 1. 开始之前

在占用 208 GB 硬盘之前，先知道这些事：

| 事实 | 详情 |
|---|---|
| 需要空间 | **208.6 GB**，需要长期占用（非临时） |
| 首次启动 | 约 10 分钟 |
| 后续启动 | 约 2 分钟；最快 47 秒进入世界 |
| 预期帧率 | 最高画质 8.7 fps，调优后 15.6 fps |
| 启动稳定性 | 约 7/10 次会冻结，除非先清管线缓存 |

这些数字你能接受，再往下看。

---

## 2. 验证硬件

### 运行自检

```powershell
pwsh -File scripts\check-system.ps1
```

在合格机器上的输出示例：

```
OS           Microsoft Windows NT 10.0.26300.0
AVX2         True
GPU          AMD Radeon(TM) 8060S Graphics
Driver       32.0.32015.7029
Free disk    E: 342.4 GB
Verdict      PASS
```

### 要求详解

**AVX2** —— 硬性要求。没有它运行时会直接拒绝启动：

```
this CPU does not support AVX2, which Xbox Series titles require
```

`VICTORY_SKIP_CPU_CHECK=1` 可绕过此检查。**只在 CPU 模拟场景**（如 Intel SDE，宿主 CPU 本身不向客户机暴露 AVX2）使用。不要在真实硬件上用它「试试看」。

**Direct3D 12 + Shader Model 6.6 + Mesh Shader** —— 同样是硬性要求。运行时会构建需要 mesh shader 支持的主机管线。GTX 10 系及更老的卡不具备：

```
a pipeline creation method that is not implemented:
the title goes without this pipeline
```

如果这条警告反复出现，说明显卡低于要求。

---

## 3. 文件结构

启动器以 `VICTORY_GAME_DIR` 为根解析路径，要求 Xbox 包结构保持原样。

```
E:\gta\Grand Theft Auto VI\
├── Game\
│   ├── game_scarlett_master.exe          114.6 MB   主程序
│   ├── levels.rpf                         72.6 GB   最大资源
│   ├── audio.rpf                          27.2 GB
│   ├── anim.rpf                            4.2 GB
│   ├── data.rpf                            459 MB
│   ├── gameos.xvd                          332 MB
│   ├── common.rpf                          6.3 MB
│   ├── bink2scarlett.dll                   0.2 MB   视频解码
│   ├── libhttpclient.gdk.dll               0.9 MB   网络
│   ├── xboxbvhbuilder.dll                  0.8 MB   BVH 构建
│   ├── amd_fidelityfx_loader_xbox.dll
│   ├── amd_fidelityfx_upscaler_xbox.dll              FSR 超分
│   ├── appxmanifest.xml
│   └── data\  pack\
│
└── Launcher\
    ├── victory-3d-rtx-pareto-residency.exe  9.5 MB
    ├── vcruntime140.dll
    └── README.txt
```

### 校验解压结果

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

每一行都必须显示 `OK`。启动时启动器会报告绑定的标题 DLL，`0 missing` 是合格标志：

```
bound  game_scarlett_master.exe: 94 hle, 421 host, 72 title, 0 missing
```

---

## 4. 环境变量

启动前设置，只在启动时读取一次。

```powershell
$env:VICTORY_GAME_DIR  = 'E:\gta\Grand Theft Auto VI\Game'
$env:VICTORY_CACHE_DIR = 'C:\gta6-cache'   # 需要约 250 GB 空余
$env:VICTORY_DATA_DIR  = 'C:\gta6-data'    # 很小，存进度与设置
$env:VICTORY_LOG       = 'info'
```

`VICTORY_CACHE_DIR` 存放翻译后的着色器与管线缓存。会涨到 200 MB 以上；若预热管线，则超过 250 MB。放在快速存储上，且必须**在游戏目录之外**。

`VICTORY_DATA_DIR` 存放存档与 `settings.xml`。与缓存分开，这样清缓存不会丢进度。

### 主机档位

`--console` 选择模拟的设备档：

| 取值 | 效果 |
|---|---|
| `series-s` | 较低画质档，内存预算小 |
| `series-x` | 较高画质档，**推荐** |

两者都能跑。`series-x` 画面更好，实测只是略慢。

---

## 5. 首次启动

```powershell
cd "E:\gta\Grand Theft Auto VI\Launcher"

.\victory-3d-rtx-pareto-residency.exe run `
  "E:\gta\Grand Theft Auto VI\Game\game_scarlett_master.exe" `
  --console series-x --execute
```

### 会发生什么，各花多久

| 阶段 | 耗时 | 你会看到 |
|---|---|---|
| 进程启动、PE 映射 | 数秒 | 控制台输出标题 ID、存储路径、绑定 DLL |
| 着色器翻译 | 首次 1–3 分钟 | `shader translated stage=...` |
| 纹理上传（约 24 GB） | 冷启动 5–8 分钟 | `textures picked by index: N uploaded` |
| 菜单 | 约 30 秒 | 窗口出现，约 10 draws/帧 |
| 进入世界 | 47–85 秒 | draws 越过 400，随后到 3,000+ |

**一瞬间黑屏、长时间停顿都是正常现象。** 光片头序列就要约 30 秒。

### 不要中途杀掉它

如果控制台停止输出但进程仍在，通常是在上传纹理。给它十分钟再判断是不是真卡住。真正的卡死可以从 `crashes.log` 辨认（见第 11 节）。

---

## 6. 后续启动

缓存热了之后，启动约 2 分钟，进入世界约 47 秒。

每次唯一必做的事 —— 清掉运行期管线缓存：

```powershell
$cache = "$env:VICTORY_CACHE_DIR\pipelines"
Remove-Item "$cache\host-pipelines.bin",`
            "$cache\early-pipelines.txt",`
            "$cache\slow-pipelines.txt" -Force -ErrorAction SilentlyContinue
```

`scripts/start-game.ps1` 会自动做这件事、固化画质设置并启动。除非你想要原始命令，否则用这个脚本。

---

## 7. 管线缓存

运行会在 `VICTORY_CACHE_DIR\pipelines\` 下放三类文件：

| 文件 | 大小 | 是否保留 |
|---|---|---|
| `known-shaders.bin` | 约 198 MB | **保留** —— 重建要几小时 |
| `known-pipelines.bin` | 约 50 MB | **保留** —— 重建要几小时 |
| `host-pipelines.bin` | 约 200 KB | 不保留 —— 按次生成，会失效 |
| `early-pipelines.txt` | 约 70 KB | 不保留 —— 按次生成，会失效 |
| `slow-pipelines.txt` | 约 1 KB | 不保留 —— 按次生成，会失效 |

按次生成的文件记录上一次会话的主机管线库。当驱动或翻译器变化，或上次会话异常结束时，这个库就失效，标题会在第一次管线绑定时冻结。

按次缓存失效的症状：

- 窗口不出现，进程直接退出
- 进程存活但日志在管线中途停写
- `crashes.log` 记录 `GPU device removed (0x887A0006)`

删掉那三个小文件即可解决。代价是几秒钟的重编译，不是几小时 —— 贵的那两个大文件你保留着。

---

## 8. 预热管线

着色器翻译一次不可避免，但管线编译可以提前做完。实测机器上：

```
83,357 条管线已知
190 秒预热全部
12,563 条成功建出主机管线
```

### 两阶段预热

**第一阶段 —— 记录标题会建什么。** 开记录跑一次，玩几分钟，退出：

```powershell
$env:VICTORY_PIPELINE_BOOK = '1'
# 启动游玩，然后退出
```

这会写出 `known-shaders.bin` 和 `known-pipelines.bin`。

**第二阶段 —— 全部编译。**

```powershell
$env:VICTORY_GAME_DIR  = 'E:\gta\Grand Theft Auto VI\Game'
$env:VICTORY_CACHE_DIR = 'C:\gta6-cache'
$env:VICTORY_DATA_DIR  = 'C:\gta6-data'

.\victory-3d-rtx-pareto-residency.exe warm
```

参数：

| 参数 | 作用 |
|---|---|
| `--jobs N` | 并行进程数（默认：逻辑核心数的三分之二） |
| `--limit N` | 最多处理 N 条 |
| `--again` | 之前建过的也重做 |
| `--used` | 只做早前运行实际绘制用到的 |

它会从中断处继续，随时打断都安全。

**效果：** 每帧丢弃的 draw 从约 911 降到约 476。这是不碰引擎的前提下，每帧工作量能砍掉的最大一块。

---

## 9. 画质设置

设置在：

```
<VICTORY_DATA_DIR>\<title-id>\storage\settings\settings.xml
```

`<title-id>` 在启动时打印为 `title  7952987A, storage ...`。

套用现成预设：

```powershell
Copy-Item assets\settings.xml `
  "C:\gta6-data\7952987A\storage\settings\settings.xml" -Force
```

游戏退出时会重写这个文件，所以每次启动前都要重新固化。各项含义见[主 README](../README.zh-CN.md#画质)。

因为显卡只占帧时间的 37%，提高这些几乎不花代价。实测最低档与最高档的差别是 10.3 对 8.7 fps。

---

## 10. 故障排查

| 现象 | 原因 | 解决 |
|---|---|---|
| 窗口不出现就退出 | 按次管线缓存失效 | 删三个小文件（§7） |
| 进程存活，日志停写 | 同上 | 同上 |
| `device removed (0x887A0006)` | 显卡停止响应 | 同上；查 `crashes.log` |
| `0x887A0004` | 设备接口不支持 | 显卡低于要求 |
| 每帧丢弃数百 draw | 管线未预热 | 跑 `warm`（§8） |
| 加载超过 10 分钟 | 无纹理缓存 | 保留 `VICTORY_CACHE_DIR`，别清空 |
| 黑屏持续 | 仍在上传 | 等待；看日志里的上传计数 |
| 随后以 `-1` 退出 | 标题自行结束 | 查 `crashes.log` 找原因 |
| 画面像是被缩放 | 显示模式不对 | `VICTORY_DISPLAY_MODE=2560x1600` |
| 每隔几秒卡顿 | 内存压力 | 调低 `VICTORY_CARD_BUFFERS_MB` |

### 分辨率

```powershell
$env:VICTORY_DISPLAY_MODE = '2560x1600'   # 面板原生尺寸
```

设成面板原生分辨率，画面最锐利、拷贝量最小。宿主实际无法呈现的模式会导致标题请求一个做不到的模式，所以优先用面板自己的尺寸。

---

## 11. 看懂日志

日志走 stderr。保存下来：

```powershell
.\victory-3d-rtx-pareto-residency.exe run ... 2> run.log
```

### 帧信息

```
12.0 fps, 83.5 ms/frame (45.5 preparing: copies 19.6 ms 137.4 MB,
textures 2.8 ms 23.4 MB; 31.4 on the GPU; 16.6 copying back 66.7 MB),
3342 draws/frame, dropped 911 without a host pipeline
```

读法：发出 3342 个 draw，其中 911 个因管线未就绪被跳过，83.5 ms 总时间里有 31.4 ms 花在显卡上。

**值得盯的是 `dropped`。** 预热之后如果仍是几百，跑 `warm --again`。

### 崩溃

```
<VICTORY_DATA_DIR>\<title-id>\crashes.log
```

```powershell
Get-Content "C:\gta6-data\7952987A\crashes.log" -Tail 20
```

典型条目：

```
host GPU failure: host GPU device removed after 1 submissions sent ahead
(0x887A0004); device removed: GPU not responding to more commands (0x887A0006)
```

这个组合几乎总是意味着按次管线缓存失效（§7）。

---

## 附录：环境变量速查

| 变量 | 用途 | 本文取值 |
|---|---|---|
| `VICTORY_GAME_DIR` | 标题包根目录 | `...\Game` |
| `VICTORY_CACHE_DIR` | 着色器与管线缓存 | 独立硬盘 |
| `VICTORY_DATA_DIR` | 存档与设置 | 独立硬盘 |
| `VICTORY_LOG` | 日志级别 | `info` |
| `VICTORY_DISPLAY_MODE` | 报告给标题的模式 | `2560x1600` |
| `VICTORY_TEXTURE_SAME` | 跳过重复上传 | `1`（10.2→15.6 fps） |
| `VICTORY_PIPELINE_WORKERS` | 管线编译线程 | `16` |
| `VICTORY_PIPELINE_BOOK` | 为 `warm` 记录管线 | 一次性设 `1` |
| `VICTORY_TEXTURE_NO_WAIT` | 不等显存稳定 | `1` |
| `VICTORY_PROCESS_PRIORITY` | 进程优先级 | `high` |
| `VICTORY_SKIP_CPU_CHECK` | 绕过 AVX2 检查 | 不要设 |
