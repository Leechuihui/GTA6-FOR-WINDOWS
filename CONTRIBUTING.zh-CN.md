# 参与贡献

**中文** · [English](CONTRIBUTING.md)

感谢你考虑参与贡献。本仓库是一份安装指南加两个辅助脚本，所以最有用的贡献是具体而明确的。

---

## 什么是有用的贡献

| 贡献类型 | 为什么有价值 |
|---|---|
| **来自其他硬件的实测数据** | 本指南的数字来自一台机器。不同显卡或 CPU 的数据是最有价值的补充。 |
| **故障排查表里没有的启动问题** | 复现它，并附上确切日志行。 |
| **修正写错的步骤** | 如果一条命令按原文执行跑不通，那是文档的缺陷。 |
| **翻译修正** | 两个语言版本必须说同一件事。出现分歧就是缺陷。 |
| **实测有收益的新调优变量** | 附上同一场景改动前后的帧率。 |

## 什么不是

- 对性能的猜测。本仓库每个数字都是实测的，请保持这一点。
- 索取游戏文件、密钥或下载镜像。本仓库不分发游戏数据，将来也不会。
- 让两个语言版本出现分歧的改动。

---

## 如何上报问题

用 **Bug report** 模板开 issue。有用的报告包含：

1. **硬件** —— `pwsh -File scripts\check-system.ps1` 的输出
2. **你执行的确切命令**
3. **日志行** —— `launch.err.log` 中失败位置附近的内容
4. **`crashes.log`**（如果存在）：
   `<VICTORY_DATA_DIR>\<title-id>\crashes.log`
5. **你预期什么** 与 **实际发生了什么**

带日志的报告通常一轮就能修好。只写「用不了」的报告无法处理。

---

## 提交 PR

1. Fork，从 `main` 切分支，做改动。
2. 如果改动了 `README.md`，在 `README.zh-CN.md` 做同样的改动。`docs/INSTALL*` 同理。
3. 如果改动了脚本，跑一次并把输出贴到 PR 描述里。本仓库两个脚本都跑真实硬件，未实际运行的脚本改动会被追问证据。
4. 在 `CHANGELOG.md` 的 `[Unreleased]` 下补一条。
5. 提交保持聚焦。一个逻辑改动一个 commit，说明写清改了什么、为什么。

### 风格

- **Markdown** —— 一句话一行，diff 更好读。参数用表格。代码块标注语言。
- **PowerShell** —— 目标 PowerShell 7（`pwsh`），但能零成本避开时，不要用会在 Windows PowerShell 5.1 上出错的写法。注释写清某个设置为什么存在，而不是它做了什么。
- **中英双语** —— 两个版本保持结构一致，读者可以互相跳转。章节编号必须对应。

---

## 提交信息

说明改动和原因。示例：

```
Fix warm resuming after interrupt

The counter was reset on every start, so an interrupted warm restarted from
the beginning instead of continuing. Verified by interrupting at 40,000 of
83,357 and observing it resume at 40,000.
```

避免 `更新文档`、`修复`、`wip` 这类写法。

---

## 范围

本仓库记录配置，不构建运行时。`victory` 本身的缺陷属于上游：
[codec-d/cool_fox](https://github.com/codec-d/cool_fox)。如果它影响了本文档描述的流程，也请在这里报，以便指南补充绕开方法。

---

## 许可

参与贡献即表示你同意以 [LICENSE](LICENSE) 中的 MIT 许可发布你的工作。
