# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.0.0] - 2026-12-18

### Added
- `SKILL.md` with a strict search-first workflow: map, pick a starting point, read narrowly, trace imports one level at a time.
- `explore.sh`: unpacks zip, tar, tar.gz, tgz, tar.bz2, tar.xz, 7z, rar archives or a plain directory, removes dependency folders, build output, lock files and binaries, and prints a compact overview without file contents.
- `fetch_repo.sh`: downloads a GitHub repository as an archive (no git history) and runs `explore.sh`. Supports private repos through `GITHUB_TOKEN`.
- `LCD_EXTRA_EXCLUDE` and `LCD_TREE_DEPTH` environment variables.
- Self-contained test suite and a GitHub Actions workflow (ShellCheck and tests).

### Notes
- SVG files are kept (they are text and can be part of an app). Large files are flagged and must never be read in full.
