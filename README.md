<div align="center">

<img src="assets/banner.svg" alt="lean-code-debug-skill: search first, read less, debug faster" width="100%">

<br>

[![CI](https://github.com/Kurdeus/lean-code-debug-skill/actions/workflows/ci.yml/badge.svg)](https://github.com/Kurdeus/lean-code-debug-skill/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Claude Skill](https://img.shields.io/badge/Claude-Skill-8A63D2.svg)](#install)
[![Shell](https://img.shields.io/badge/scripts-bash-4EAA25.svg)](skill/lean-code-debug-skill/scripts)

**A Claude skill that finds bugs the way a developer does: search, then follow the imports.
It never reads your whole codebase.**

[Install](#install) · [Usage](#usage) · [How it works](#how-it-works) · [FAQ](#faq) · [Contributing](CONTRIBUTING.md)

</div>

---

## Why

When you upload a project archive and ask an AI assistant to find a bug, it may inspect far more files than the problem requires. That wastes context and can consume your usage quota before the actual issue is identified.

A more efficient approach is to start with the available clues, search for relevant code, inspect only the matching sections, and follow dependencies incrementally.

**lean-code-debug-skill encourages this focused investigation workflow.**

| | Without the skill | With the skill |
|---|---|---|
| First step | Read files to understand the project | Map the project structure without printing source contents |
| Finding the issue | Browse broadly and search inconsistently | Search for the error, feature, or relevant symbol |
| Reading code | Open entire files unnecessarily | Inspect only relevant lines and surrounding context |
| Following dependencies | Explore unrelated parts of the project | Trace relevant callers, callees, and data sources |
| Large or generated files | May consume unnecessary context | Excluded from initial exploration and searches |
| Vague requests | Start broad investigations | Ask one focused clarification question |

The skill is designed with limited plans, including the Free plan, in mind.

## Install

### Claude.ai (web, desktop, mobile)

1. Download [`dist/lean-code-debug-skill.skill`](dist/lean-code-debug-skill.skill).
2. Open **Settings → Capabilities → Skills** and upload the file. Menu names may vary slightly between versions. Skills may require code execution to be enabled.
3. Start a conversation, attach your project archive, and describe the issue.

### Claude Code

Copy the skill folder into your personal or project-specific skills directory:

```bash
# Personal installation (all projects)
mkdir -p ~/.claude/skills
cp -r skill/lean-code-debug-skill ~/.claude/skills/

# Project-specific installation
mkdir -p .claude/skills
cp -r skill/lean-code-debug-skill .claude/skills/
```

### Build the package yourself

```bash
git clone https://github.com/Kurdeus/lean-code-debug-skill.git
cd lean-code-debug-skill
bash scripts/package.sh
```

This creates `dist/lean-code-debug-skill.skill`.

## Usage

Attach your project and describe the problem. Mention the skill by name if it does not trigger automatically.

```text
Use lean-code-debug-skill.

The attached project crashes with:
TypeError: Cannot read properties of undefined (reading 'id')
at UserCard.jsx:58

Find the cause and suggest a minimal fix.
```

More ready-to-use prompts are available in [`examples/prompts.md`](examples/prompts.md).

**For better results and lower usage:**

- Provide the exact error message or stack trace whenever possible.
- Mention the affected screen, route, function, or component if you know it.
- If the first investigation is inconclusive, provide one additional clue, such as a log line or reproduction step, instead of requesting a complete re-scan.

## How it works

```text
       Archive / Folder / GitHub Repository
                       │
                       ▼
          ┌────────────────────────┐
          │ 1. Explore and Map     │
          │    explore.sh          │
          └────────────┬───────────┘
                       │
                       ▼
          ┌────────────────────────┐
          │ 2. Identify a Starting │
          │    Point               │
          └────────────┬───────────┘
                       │
                       ▼
          ┌────────────────────────┐
          │ 3. Search and Inspect  │
          │    rg → Targeted Read  │
          └────────────┬───────────┘
                       │
                       ▼
          ┌────────────────────────┐
          │ 4. Trace Dependencies  │
          │    One Step at a Time  │
          └────────────┬───────────┘
                       │
              Only if necessary
                       │
                       ▼
          ┌────────────────────────┐
          │ Optional AST / LSP     │
          │ Structural / Semantic  │
          │ Investigation          │
          └────────────┬───────────┘
                       │
                       ▼
          ┌────────────────────────┐
          │ 5. Report Findings     │
          │ Cause + File:Line      │
          │ Minimal Patch          │
          └────────────────────────┘
```

The investigation follows a simple principle:

**Use the cheapest reliable method first.**

1. **Explore:** Map the project structure without dumping source code into the context.
2. **Locate:** Start from a stack trace, error message, feature name, or relevant symbol.
3. **Search:** Use `rg` (ripgrep) as the primary search tool. Fall back to `grep` only when `rg` is unavailable.
4. **Inspect:** Open only relevant files and line ranges.
5. **Trace:** Follow relevant dependencies incrementally instead of generating a complete dependency graph.
6. **Escalate:** Use AST or LSP only when text-based investigation cannot reliably answer a specific question.
7. **Report:** Provide the identified cause, relevant locations, and a minimal solution.

The design target is for `rg`-based investigation to handle approximately **90–95% of tasks**. This is a design objective, not a measured benchmark.

## What's in this repository

```text
lean-code-debug-skill/
├── skill/
│   └── lean-code-debug-skill/
│       ├── SKILL.md
│       └── scripts/
│           ├── explore.sh
│           └── fetch_repo.sh
├── tests/
│   └── run_tests.sh
├── scripts/
│   └── package.sh
├── dist/
│   └── lean-code-debug-skill.skill
├── examples/
│   └── prompts.md
├── .github/
└── README.md
```

| File | Purpose |
|---|---|
| `SKILL.md` | Instructions that guide the AI assistant's investigation |
| `explore.sh` | Extracts or prepares a project and prints a structural overview |
| `fetch_repo.sh` | Downloads a GitHub repository archive and runs the exploration script |
| `run_tests.sh` | Runs the project's self-contained tests |
| `package.sh` | Builds the installable `.skill` package |

## The scripts

### `explore.sh`

```bash
explore.sh <archive|directory> [dest]
```

Supports:

- `.zip`
- `.tar`
- `.tar.gz` / `.tgz`
- `.tar.bz2`
- `.tar.xz`
- `.7z`
- `.rar`
- Plain directories

`7z` and `rar` archives require `7z` or `unrar` to be installed.

The script skips common dependency, build, cache, and version-control directories, lists what it skipped, and reports whether `rg` is available.

**Common excluded directories include:**

- `node_modules`, `.git`
- `venv`, `.venv`, `__pycache__`
- `build`, `dist`, `target`, `coverage`
- `.next`, `.nuxt`, `.turbo`, `.cache`
- `Pods`, `.gradle`, `.idea`, `.vscode`
- `.dart_tool`, `DerivedData`

**Common excluded files include:**

- Minified files and source maps
- Logs
- Images, audio, and video
- Fonts
- Compiled binaries
- Nested archives
- Database files

**Important files are preserved where possible**, including dependency lock files such as `package-lock.json`, `yarn.lock`, `pnpm-lock.yaml`, `poetry.lock`, and `Cargo.lock`. These files may be essential when investigating or upgrading dependencies.

SVG files are also preserved because they are text-based and may contain relevant application assets.

Large files can be flagged during exploration so they are not unnecessarily read in full.

### Configuration

The script supports these environment variables:

| Variable | Default | Purpose |
|---|---|---|
| `LCD_EXTRA_EXCLUDE` | Empty | Additional directory names to exclude, separated by spaces |
| `LCD_KEEP` | Empty | Default-excluded directory names to keep, e.g. `build target` |
| `LCD_TREE_DEPTH` | `3` | Maximum depth of the printed project tree |

Example:

```bash
LCD_EXTRA_EXCLUDE="legacy vendor" LCD_TREE_DEPTH=4 \
bash skill/lean-code-debug-skill/scripts/explore.sh my-project.zip
```

### `fetch_repo.sh`

```bash
fetch_repo.sh <owner/repo|url> [ref]
```

Downloads a GitHub repository archive without its Git history and then runs `explore.sh`.

Set `GITHUB_TOKEN` when accessing private repositories that your account is authorized to access.

### Privacy and output

Both scripts focus on project structure rather than source contents. Their overview output includes information such as file names, counts, and sizes.

Files such as `.env`, `.pem`, and `.key` are not printed as source content; they may be counted or identified during exploration.

**This is not a guarantee that uploaded projects contain no secrets.** Always remove credentials, tokens, private keys, and other sensitive information before uploading a project.

### Run the scripts manually

```bash
bash skill/lean-code-debug-skill/scripts/explore.sh my-project.zip

bash skill/lean-code-debug-skill/scripts/fetch_repo.sh octocat/Hello-World
```

## FAQ

**Does this guarantee lower usage?**

No. It is designed to reduce unnecessary file inspection, which is often an avoidable source of context consumption. Actual savings depend on the project, the task, and how much investigation is required. The skill itself adds a small fixed instruction cost, so its instructions are kept concise.

**How much of the investigation uses `rg`?**

The design target is for targeted `rg` searches and incremental inspection to handle approximately 90–95% of tasks. AST and LSP are reserved for cases where text-based investigation is insufficient. This percentage has not yet been established through a formal benchmark.

**The skill did not trigger. What should I do?**

Mention it explicitly in your message:

```text
Use lean-code-debug-skill.
```

Skills are selected based on their descriptions, and automatic activation is not guaranteed.

**I want a full review of the entire project.**

You can request one. The skill explains once that a full review requires substantially more resources, then follows your choice.

**Will it read my secrets?**

The skill instructs the assistant not to print credentials, keys, or private configuration values. The scripts also avoid displaying the contents of sensitive files. However, no automated process can guarantee that every secret is identified. Remove sensitive information before uploading your project.

**Does GitHub repository fetching work offline?**

No. `fetch_repo.sh` requires network access to GitHub. If network access is unavailable, upload a project archive instead.

**Does it work on Windows?**

The scripts target Linux and macOS environments. On Windows, use WSL or Git Bash to run them manually. Claude's execution environment may also provide a Linux environment.

## Development

Run the tests:

```bash
bash tests/run_tests.sh
```

Run ShellCheck:

```bash
shellcheck skill/lean-code-debug-skill/scripts/*.sh \
  tests/*.sh scripts/*.sh
```

Build the package:

```bash
bash scripts/package.sh
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for contribution guidelines and [CHANGELOG.md](CHANGELOG.md) for release history.

## Roadmap

- [ ] Optional language-specific import tracers (JavaScript/TypeScript, Python, Go, Java)
- [ ] Monorepo support and package-level search scoping
- [ ] A lightweight evaluation suite to measure files inspected and context usage per task

## License

[MIT](LICENSE) © 2026 [Kurdeus](https://github.com/Kurdeus)
