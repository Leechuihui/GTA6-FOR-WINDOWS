# Changelog

All notable changes to this repository are recorded here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

Nothing yet.

---

## [1.0.0] — 2026-12-10

First public release of the installation guide.

### Added

- `README.md` and `README.zh-CN.md` — bilingual entry points with a language
  switcher at the top of each.
- `docs/INSTALL.md` and `docs/INSTALL.zh-CN.md` — full step-by-step
  installation, kept in parallel structure so the two can be read side by side.
- `scripts/check-system.ps1` — reports OS, AVX2, GPU and driver, RAM, free
  disk, and whether the game files are complete. Verified against AVX2
  detection and a real 208.6 GB package.
- `scripts/start-game.ps1` — clears the run-local pipeline cache, pins the
  graphics settings the title rewrites on exit, launches, and raises the game
  window. Verified end to end.
- `assets/settings.xml` — graphics preset tuned on Ryzen AI MAX+ 395 at
  2560×1600.
- Screenshots and a 10-second `docs/preview.mp4` capture.

### Documented

- Hardware requirements, including that AVX2 and mesh shaders are hard
  requirements rather than recommendations.
- The 208.6 GB file layout and a command to verify the extraction.
- First-run timing: about 10 minutes cold, 2 minutes warmed, 47 seconds best
  case to reach the in-world view.
- That roughly 7 of 10 launches freeze at the first pipeline bind unless the
  three run-local pipeline cache files are cleared, and why the two large
  caches must be kept.
- Frame-time breakdown: 83.5 ms totals 31.4 ms GPU, 19.6 ms upload copy,
  16.6 ms copy-back, 15.9 ms other preparation — GPU is only 37%, which is
  why the lowest and highest graphics presets differ by only 16% in frame
  rate (10.3 vs 8.7 fps).
- Measured tuning wins: `VICTORY_TEXTURE_SAME=1` takes 10.2 to 15.6 fps;
  `VICTORY_PIPELINE_WORKERS=16` cuts dropped draws from 911 to 476.
- Warming pipelines: 83,357 pipelines in 190 seconds, 12,563 producing host
  pipelines.

### Notes

- Measured on one machine: AMD Ryzen AI MAX+ 395, Radeon 8060S (RDNA 3.5,
  driver 32.0.32015.7029), 111.6 GB unified memory, Windows 11 Pro build
  26300, `victory` 0.1.0.
- The guide states plainly that 8.7 fps is not a perfect port, so the
  performance section cannot be read as a guarantee.

[Unreleased]: https://github.com/Leechuihui/GTA6-FOR-WINDOWS/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/Leechuihui/GTA6-FOR-WINDOWS/releases/tag/v1.0.0
