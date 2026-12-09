# Security Policy

## What this repository is

A documentation repository plus two PowerShell helper scripts. It distributes
**no binaries, no game data, and no executable code** beyond readable text
scripts.

That bounds what a security report can be about here:

| In scope | Out of scope |
|---|---|
| A script in `scripts/` doing something it should not (reading unrelated files, writing outside its stated paths, network access) | Vulnerabilities in `victory` itself — report those to [codec-d/cool_fox](https://github.com/codec-d/cool_fox) |
| A download link in this repo pointing somewhere malicious | Vulnerabilities in the game |
| Instructions in the docs that would harm a user's system or data | Anything requiring game files to trigger |
| Credentials accidentally committed | |

## Reporting

**Do not open a public issue for a security problem.**

Use GitHub's private reporting:
<https://github.com/Leechuihui/GTA6-FOR-WINDOWS/security/advisories/new>

Include:

- what the problem is
- how to reproduce it
- what an attacker could do with it
- the version or commit you checked

## Response

| Stage | Target |
|---|---|
| Acknowledgement | within 7 days |
| Initial assessment | within 14 days |
| Fix or documented mitigation | best effort, communicated in the advisory |

This is a single-maintainer project, so these are intents rather than
guarantees. If a report needs a fix in a script, the fixed version is released
as a new tag and the advisory says which tags are affected.

## What the scripts do

For transparency, both scripts are short enough to read before running.
Stated plainly:

`scripts/check-system.ps1`
- reads OS version, CPU name, AVX2 capability, GPU name and driver version,
  RAM size, free disk space, and whether expected game files exist
- reads these through standard CIM/WMI queries and filesystem checks
- makes no network requests
- writes nothing

`scripts/start-game.ps1`
- deletes three cache files under `VICTORY_CACHE_DIR\pipelines`
- rewrites `<VICTORY_DATA_DIR>\<title-id>\storage\settings\settings.xml`
  to pin graphics settings, unless `-NoPin` is passed
- creates `VICTORY_CACHE_DIR` and `VICTORY_DATA_DIR` if missing
- sets `VICTORY_*` environment variables
- starts the launcher executable and raises its window
- writes logs under a `gta6-logs` directory next to the cache

Neither script downloads anything, contacts any server, or touches paths it
does not name above. If you find a discrepancy between this description and
the code, that is a security report — please file it.

## Supported versions

| Version | Supported |
|---|---|
| 1.0.x | yes |
| older | no |

## Credentials

No tokens, keys, or credentials belong in this repository. If you find one
committed, report it privately and it will be removed and revoked.
