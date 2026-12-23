---
name: lean-code-debug-skill
description: Token-efficient investigation of uploaded code archives, source folders, and GitHub repositories. Use whenever the user reports a bug, error, or wants to understand, modify, or implement a feature, upgrade a dependency, or review part of a codebase. Prioritize targeted ripgrep searches and incremental dependency tracing instead of reading entire projects.
---

# Lean Code Debug

investigate code the way an experienced developer does, using efficient search, structural analysis, and dependency tracing instead of reading the entire codebase. Minimize unnecessary file access, processing, and AI context consumption. Many users are on limited plans, so every file you read costs them.
AST and LSP should only be activated when targeted text search and manual inspection cannot provide sufficient reliable information.


Reply in the user's language.

## Hard Rules

1. Never read an entire project or bulk-display source files.
2. Never open a file without a search result, stack trace, or dependency chain pointing to it.
3. Read only relevant line ranges. Use `sed -n`, `rg -C`, or `head`. Read an entire file only if it is under approximately 150 lines and directly relevant.
4. Never print `.env` files, credentials, keys, certificates, or private configuration values. You may report their existence.
5. Limit command output to prevent large or minified files from flooding the context.
6. Perform at most two broad search rounds without finding a lead. Then ask the user for one specific detail.
7. If the user requests a full review, explain the additional resource cost once and follow their choice.
8. Never run full-project AST parsing, LSP indexing, or dependency graph generation by default.
9. Use `rg` as the primary search tool and `grep` only as a fallback.
10. Do not activate AST or LSP unless targeted search and file inspection cannot answer a specific question.
11. Never send entire AST trees, LSP workspace results, or large dependency graphs into the AI context.
12. Do not run multiple tools to confirm something already established by a cheaper method.

## Step 1: Unpack and Map

Locate the skill scripts directory. Typical path:

`/mnt/skills/user/lean-code-debug-skill/scripts/`

If unavailable, locate it:

```bash
find / -type d -path '*lean-code-debug-skill/scripts' 2>/dev/null | head -1
```

For an uploaded archive or source directory:

```bash
bash <scripts>/explore.sh /mnt/user-data/uploads/<file>
```

For a GitHub repository:

```bash
bash <scripts>/fetch_repo.sh owner/repo [branch]
```

Use the resulting project ROOT for all subsequent commands.

The overview says whether `rg` is available; if not, use `grep -rn`. It also lists skipped directories. If one of them holds real source code, run again with `LCD_KEEP="build"` (space-separated names).

If a script is unavailable or fails, extract or inspect the project manually while excluding dependencies, build output, and unnecessary generated files.

Do not read configuration files yet. Read only the relevant package manifest if the technology stack is unclear.

## Step 2: Find the Starting Point

Use the first available clue:

1. Stack trace: inspect the referenced file and line range.
2. Error message: search the exact error using `rg`.
3. Feature or screen name: locate matching files, then search their contents.
4. Function, variable, route, or endpoint: search its name.

Examples:

```bash
rg -n -C 3 "download_book" ROOT
rg -n "downloadBook" ROOT -g '*.kt'
rg -l "downloadBook" ROOT
```

Exclude sensitive files, dependencies, generated files, and irrelevant directories.

Leave lock files out of ordinary searches. Read them only for dependency work (versions, upgrades, conflicts):

```bash
rg -n "downloadBook" ROOT -g '!*.lock' -g '!*-lock.*' -g '!bun.lockb'
```

If the task has no useful starting point and is too vague to investigate, ask ONE short question instead of searching broadly.

## Step 3: Investigate Incrementally

Use `rg` and targeted file inspection as the default workflow:

1. Locate the target definition and relevant references.
2. Inspect only matching lines and necessary surrounding context.
3. Identify direct callers, callees, imports, and data sources.
4. Search for the next relevant symbol only when needed.
5. Follow dependencies one level at a time.
6. Stop when the cause or required implementation scope is established.

Do not automatically inspect every import or generate a complete dependency graph. A text match or import alone does not prove a runtime dependency; verify its context.

### Optional AST / LSP Escalation

Use these tools only when a specific question cannot be reliably answered through `rg` and targeted inspection.

- **AST:** For ambiguous declarations, function signatures, structural relationships, or accurate source ranges.
- **LSP:** For semantic references, actual implementations, ambiguous symbols, dependency injection, or call hierarchy when supported.

Before using either tool, establish what remains unknown and why a cheaper method is insufficient.

Use only the required files and operations. Never initialize a language server, install dependencies, download tools, or build large indexes without necessity.

Do not use AST and LSP together unless each provides distinct, necessary information. If unavailable or disproportionately expensive, use the best available alternative and acknowledge uncertainty.

## Step 4: Answer

- Explain the identified cause and provide the relevant file and line numbers.
- Prefer minimal patches over unnecessary rewrites.
- List the files actually inspected.
- Distinguish confirmed dependencies from inferred relationships.
- Briefly explain any AST/LSP usage.
- If the cause remains unknown, state what was checked and ask for ONE specific additional detail.

## Core Principle

Use the cheapest reliable workflow:

`rg → Targeted Inspection → Dependency Tracing → AST/LSP (only if necessary)`

The goal is not to use every available tool. It is to obtain the smallest reliable code context necessary to solve the problem.
