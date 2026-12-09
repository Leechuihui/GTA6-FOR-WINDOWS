# Contributing

[**中文**](CONTRIBUTING.zh-CN.md) · **English**

Thanks for considering a contribution. This repository is an installation
guide plus two helper scripts, so the kinds of contributions that help most
are narrow and concrete.

---

## What is useful

| Contribution | Why it helps |
|---|---|
| **A measurement from different hardware** | The guide's numbers come from one machine. Data from another GPU or CPU is the single most valuable addition. |
| **A startup problem not in the troubleshooting table** | Reproduce it, and include the exact log lines. |
| **A correction to a wrong step** | If a command does not work as written, that is a bug in the docs. |
| **A translation fix** | Both language versions must say the same thing. If they diverge, that is a defect. |
| **A new tuning variable that measurably helps** | Include before/after fps from the same scene. |

## What is not useful

- Guesses about performance. Every number in this repo is measured; keep it
  that way.
- Requests for game files, keys, or download mirrors. This repository ships
  no game data and will not start doing so.
- Changes that make the two language versions disagree.

---

## Reporting a problem

Open an issue using the **Bug report** template. Useful reports contain:

1. **Hardware** — output of `pwsh -File scripts\check-system.ps1`
2. **The exact command** you ran
3. **Log lines** — the section of `launch.err.log` around the failure
4. **`crashes.log`** if one exists:
   `<VICTORY_DATA_DIR>\<title-id>\crashes.log`
5. **What you expected** versus what happened

A report with logs is usually fixable in one round. A report that only says
"it doesn't work" cannot be acted on.

---

## Pull requests

1. Fork, branch from `main`, make the change.
2. If you touched `README.md`, make the same change in `README.zh-CN.md`.
   Same for `docs/INSTALL*`.
3. If you touched a script, run it once and paste the output in the PR
   description. Both scripts here run against real hardware, so a script
   change that was not executed will be asked for evidence.
4. Update `CHANGELOG.md` under `[Unreleased]`.
5. Keep commits focused. One logical change per commit, with a message that
   says what changed and why.

### Style

- **Markdown** — one sentence per line makes diffs readable. Tables for
  parameters. Fenced code blocks with a language tag.
- **PowerShell** — target PowerShell 7 (`pwsh`), but avoid constructs that
  break on Windows PowerShell 5.1 where it costs nothing to avoid them.
  Comment why a setting exists, not what it does.
- **English and Chinese** — keep the two versions structurally identical so a
  reader can jump between them. Section numbering must match.

---

## Commit messages

State the change and the reason. Example:

```
Fix warm resuming after interrupt

The counter was reset on every start, so an interrupted warm restarted from
the beginning instead of continuing. Verified by interrupting at 40,000 of
83,357 and observing it resume at 40,000.
```

Avoid `update docs`, `fix`, `wip`.

---

## Scope

This repo documents a configuration, it does not build the runtime. Bugs in
`victory` itself belong upstream:
[codec-d/cool_fox](https://github.com/codec-d/cool_fox). Still report them
here if they affect the documented procedure, so the guide can mention the
workaround.

---

## License

By contributing you agree your work is licensed under the MIT license in
[LICENSE](LICENSE).
