<div align="center">

<img src="assets/banner.svg" alt="lean-code-debug-skill: search first, read less, debug faster" width="100%">

<br>

[![CI](https://github.com/Kurdeus/lean-code-debug-skill/actions/workflows/ci.yml/badge.svg)](https://github.com/Kurdeus/lean-code-debug-skill/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Claude Skill](https://img.shields.io/badge/Claude-Skill-8A63D2.svg)](#install)
[![Shell](https://img.shields.io/badge/scripts-bash-4EAA25.svg)](skill/lean-code-debug-skill/scripts)

**A Claude skill that finds bugs the way a developer does: search, then follow the imports.<br>It never reads your whole codebase.**

[Install](#install) · [Usage](#usage) · [How it works](#how-it-works) · [FAQ](#faq) · [Contributing](CONTRIBUTING.md)

</div>

---

## Why

When you upload a zipped project to a chat and say "find the bug", the model may open a large share of your files. That burns through context and, on limited plans, through your usage limit, long before it reaches the real problem.

Tools such as Claude Code do not work that way. They look at the structure, search for the error text or the feature name, open only the matching lines, and follow imports from there.

**lean-code-debug-skill teaches the chat the same habit.**

| | Without the skill | With the skill |
|---|---|---|
| First step | Open many files to "get a feel" | Print the folder tree and config file names only |
| Finding the bug | Read everything, then think | `grep` the error text or feature name |
| Reading code | Whole files | The 20 to 60 lines around each match |
| Following the cause | Re-read the project | Caller, then callee, then data source |
| `node_modules`, `dist`, lock files, images | Possibly opened | Removed before anything is read |
| Vague request | Read broadly and hope | Asks one short question |

## Install

### Claude.ai (web, desktop, mobile)

1. Download [`dist/lean-code-debug.skill`](dist/lean-code-debug-skill.skill).
2. Open **Settings → Capabilities → Skills** and upload the file. Menu names can vary a little between versions, and Skills may require code execution to be enabled.
3. Start a chat, attach your project archive, and describe the problem (see [Usage](#usage)).

### Claude Code

Copy the skill folder into your personal or project skills directory:

```bash
# personal (all projects)
mkdir -p ~/.claude/skills
cp -r skill/lean-code-debug-skill ~/.claude/skills/

# or only for one project
mkdir -p .claude/skills
cp -r skill/lean-code-debug-skill .claude/skills/
```

### Build the package yourself

```bash
git clone https://github.com/Kurdeus/lean-code-debug-skill.git
cd lean-code-debug-skill
bash scripts/package.sh        # creates dist/lean-code-debug-skill.skill
```

## Usage

Attach your project and say what is wrong. Mention the skill by name if it does not trigger on its own.

```text
Use lean-code-debug-skill. The attached zip crashes with:
TypeError: Cannot read properties of undefined (reading 'id') at UserCard.jsx:58
Find the cause.
```

More ready-to-paste prompts are in [`examples/prompts.md`](examples/prompts.md).

**For the best result and the lowest cost:**

- Paste the exact error text or stack trace.
- Name the screen, route, or function if you know it.
- Add one new fact when a first answer misses (a log line, a reproduction step) rather than asking for a full re-scan.

## How it works

```text
 your archive / folder / GitHub repo
              │
              ▼
   ┌─────────────────────┐   removes node_modules, .git, build output,
   │ 1. explore.sh       │   lock files, images and other binaries.
   │    map, no contents │   prints: counts, tree, config names, big files
   └──────────┬──────────┘
              ▼
   ┌─────────────────────┐   stack trace → error text → feature name
   │ 2. pick a start     │   → function name. Vague? Ask ONE question.
   └──────────┬──────────┘
              ▼
   ┌─────────────────────┐   grep, then sed -n / grep -C to read only
   │ 3. read narrowly    │   the relevant lines; follow imports one
   └──────────┬──────────┘   level at a time
              ▼
   ┌─────────────────────┐   cause + file:line + minimal patch,
   │ 4. answer           │   plus the list of files actually read
   └─────────────────────┘
```

### What is in this repository

```text
lean-code-debug-skill/
├── skill/lean-code-debug-skill/
│   ├── SKILL.md              # the instructions Claude follows
│   └── scripts/
│       ├── explore.sh        # unpack + clean + overview (no file contents)
│       └── fetch_repo.sh     # download a GitHub repo, then explore it
├── tests/run_tests.sh        # self-contained tests (no network)
├── scripts/package.sh        # builds dist/lean-code-debug-skill.skill
├── dist/lean-code-debug-skill.skill
├── examples/prompts.md
└── .github/                  # CI and issue template
```

### The scripts

`explore.sh <archive|directory> [dest]` supports `.zip`, `.tar`, `.tar.gz`/`.tgz`, `.tar.bz2`, `.tar.xz`, `.7z`, `.rar`, and plain directories (`7z` and `rar` need `7z` or `unrar` installed). It skips:

- **Directories:** `node_modules`, `.git`, `venv`, `.venv`, `__pycache__`, `build`, `dist`, framework caches such as `.next`, `.nuxt`, `.turbo`, `.cache`, plus `Pods`, `.gradle`, `target`, `coverage`, `.idea`, `.vscode`, `.dart_tool`, `DerivedData`
- **Files:** lock files, minified and source-map files, logs, images, audio, video, fonts, compiled binaries, archives, databases
- **Kept on purpose:** SVG (it is text and can be part of an app). Large files are flagged so they are never read in full.

Options through environment variables:

| Variable | Default | Purpose |
|---|---|---|
| `LCD_EXTRA_EXCLUDE` | empty | Extra directory names to skip, space separated (for example `"legacy vendor"`) |
| `LCD_TREE_DEPTH` | `3` | Depth of the printed tree |

`fetch_repo.sh <owner/repo | url> [ref]` downloads a repository archive without git history and then runs `explore.sh`. Set `GITHUB_TOKEN` for private repositories you can access.

Both scripts print **structure only**: names, counts, and sizes. They never print file contents, and `.env`, `.pem`, and `.key` files are only counted.

### Run the scripts by hand

```bash
bash skill/lean-code-debug-skill/scripts/explore.sh my-project.zip
bash skill/lean-code-debug-skill/scripts/fetch_repo.sh octocat/Hello-World
```

## FAQ

**Does this guarantee lower usage?**
It removes the biggest avoidable cost, which is reading files that have nothing to do with the problem. Exact savings depend on your project and on how precise your request is. The skill itself adds a small fixed cost, so `SKILL.md` is kept short.

**It did not trigger. What now?**
Mention it in your message: "Use lean-code-debug-skill". Skills are matched from their description and the model may occasionally skip one.

**I want a full review of everything.**
Say so. The skill asks once for confirmation because it will use much more of your limit, then follows your choice.

**Will it read my secrets?**
The skill instructs Claude never to print `.env` files, keys, or credentials, and the scripts only count such files. Still, remove secrets from anything you upload.

**Does it work offline for GitHub repos?**
No. `fetch_repo.sh` needs network access to `github.com`. If your environment blocks it, upload an archive instead.

**Windows?**
The scripts target Linux and macOS (and the Linux environment where Claude runs code). On Windows, use WSL or Git Bash if you want to run them yourself.

## Development

```bash
bash tests/run_tests.sh
shellcheck skill/lean-code-debug-skill/scripts/*.sh tests/*.sh scripts/*.sh
bash scripts/package.sh
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines and [CHANGELOG.md](CHANGELOG.md) for releases.

## Roadmap

- [ ] Optional language-specific import tracers (JS/TS, Python, Go, Java)
- [ ] Monorepo hints (scope the search to one package)
- [ ] A short evaluation set to measure files read per task

## License

[MIT](LICENSE) © 2026 [Kurdeus](https://github.com/Kurdeus)
