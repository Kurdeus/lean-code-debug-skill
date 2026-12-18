# Contributing

Thanks for helping make this skill better. Small, focused pull requests are the easiest to review.

## Setup

```bash
git clone https://github.com/Kurdeus/lean-code-debug-skillg.git
cd lean-code-debug-skillg
bash tests/run_tests.sh
```

You need `bash`, `zip`, `unzip`, and `tar`. Optional: `shellcheck`, `7z`, `unrar`.

## Guidelines

- Keep `SKILL.md` short. It is loaded into the model's context whenever the skill triggers, so every line costs tokens.
- Scripts must **never print file contents**. They only print structure, names, counts, and sizes.
- Keep the scripts portable (Linux and macOS): avoid Bash 4-only features such as `mapfile`.
- Add or update a test in `tests/run_tests.sh` for every behavior change.
- Run ShellCheck before opening a PR:
  ```bash
  shellcheck skill/lean-code-debug-skillg/scripts/*.sh tests/*.sh scripts/*.sh
  ```
- After changing anything under `skill/`, rebuild the package:
  ```bash
  bash scripts/package.sh
  ```
- Add a line to `CHANGELOG.md`.

## Reporting problems

Use the bug report template. The most useful reports include the archive type, the command that was run, and the output of `explore.sh` (it contains no source code).
