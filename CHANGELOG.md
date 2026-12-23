# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.1.0] - 2026-12-23

### Changed
- `SKILL.md`: `rg`-first workflow with optional AST/LSP escalation.
- `explore.sh` now keeps dependency lock files.
- `explore.sh` reports `rg` availability and skipped directories; new `LCD_KEEP` variable.
- `SKILL.md`: lock files are left out of ordinary searches; removed the plan and percentage notes.
- `SKILL.md`: removed the blank line before the frontmatter.
- `README.md` updated; added `examples/prompts.md`.

### Fixed
- Scripts failed to run because of CRLF line endings; `.gitattributes` now enforces LF.
- `explore.sh` refuses a destination that would delete the source, the current or the home directory.
- `fetch_repo.sh` uses the same temp folder as `explore.sh`.

## [1.0.0] - 2026-12-18

### Added
- `SKILL.md` with a strict search-first workflow: map, pick a starting point, read narrowly, trace imports one level at a time.
- `explore.sh`: unpacks zip, tar, tar.gz, tgz, tar.bz2, tar.xz, 7z, rar archives or a plain directory, removes dependency folders, build output, lock files and binaries, and prints a compact overview without file contents.
- `fetch_repo.sh`: downloads a GitHub repository as an archive (no git history) and runs `explore.sh`. Supports private repos through `GITHUB_TOKEN`.
- `LCD_EXTRA_EXCLUDE` and `LCD_TREE_DEPTH` environment variables.
- Self-contained test suite and a GitHub Actions workflow (ShellCheck and tests).

### Notes
- SVG files are kept (they are text and can be part of an app). Large files are flagged and must never be read in full.
