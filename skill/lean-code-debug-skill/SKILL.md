---
name: lean-code-debug-skill
description: Token-efficient way to investigate a zipped project, uploaded source folder, or GitHub repo when the user reports a bug, error, or wants to understand/change one feature. Use whenever the user uploads a code archive (zip, tar, tar.gz, 7z, rar), shares a GitHub repo, or points to a codebase and wants to find a problem, trace a feature, or review part of the code. Instead of reading all source files, explore the structure, search with grep for the error or feature keyword, open only the matching files and line ranges, and follow imports one level at a time. Trigger even if the user does not mention tokens, limits, or dependencies.
---

# Lean Code Debug

Goal: find the problem the way a developer does, with search and import tracing, NOT by reading the whole codebase. Many users are on limited plans, so every file you read costs them.

Reply in the user's language.

## Hard rules

1. Never read a whole project. No `cat *`, no `find -exec cat`, no bulk `view`.
2. Never open a file before a search or the import chain points to it.
3. Read only the needed range: `sed -n 'START,ENDp' file`, `grep -n -C 8 'pattern' file`, or `head -n 60 file`. Read a whole file only if it is under about 150 lines AND directly implicated.
4. Never print `.env` files, keys, or credentials. You may say they exist, nothing more.
5. Cap search output: always pipe through `cut -c1-220 | head -30` so minified or very long lines cannot flood the context.
6. At most 2 search rounds without a lead. Then ask the user (see Step 2).
7. Exception: if the user explicitly asks you to read everything or do a full review, confirm once that it will use much more of their limit, then follow their choice.

## Step 1: Unpack and map (no file contents)

Locate the scripts folder of this skill. Typical path: `/mnt/skills/user/lean-code-debug-skill/scripts/`. If it is not there:

```bash
find / -type d -path '*lean-code-debug-skill/scripts' 2>/dev/null | head -1
```

**Archive or folder** (zip, tar, tar.gz, tgz, tar.bz2, tar.xz, 7z, rar, or a directory):

```bash
bash <scripts>/explore.sh /mnt/user-data/uploads/<file> 
```

**GitHub repo** (uses a plain archive download, no git history):

```bash
bash <scripts>/fetch_repo.sh owner/repo [branch]
```

Both print: file counts by type, a depth-3 tree, config and entry file names, large files, and the project ROOT path. They remove dependency folders, build output, lock files, and binaries. Use ROOT in all later commands.

If a script is unavailable or fails, do it manually: extract while skipping `node_modules`, `.git`, `venv`, `build`, `dist`, `.next`, `Pods`, `.gradle`, `target`, lock files, images, and binaries, then `find` to view the structure. For a GitHub repo you can also fetch single files by URL instead of the whole repo.

Do not read config files yet. Read only `package.json` (or the equivalent) if the stack is unclear.

## Step 2: Pick a starting point

Use, in order of preference:

1. **Stack trace**: take the file path and line number, open just that range.
2. **Error message text**: `grep -rn "exact message" ROOT | cut -c1-220 | head -30`
3. **Feature or screen name** (login, checkout, ...): look at file names first (`find ROOT -iname '*login*'`), then content.
4. **Function, variable, route, or endpoint** the user named: `grep -rn "name" ROOT | cut -c1-220 | head -30`

When matches may be many, use `grep -rln` (file names only) first.

If the user gave none of these and the problem is vague, ask ONE short question: the exact error text, the screen or feature name, or the file where it happens. Do not read broadly to compensate.

## Step 3: Read narrowly, trace dependencies

1. From the matches pick the 1 to 3 most likely files. Read only the relevant function or range (about 20 to 60 lines).
2. To follow the cause, look at that range's imports and calls, then find the definition: `grep -rnE "(function|def|class|const) name" ROOT | head`. Read only that definition.
3. Go one level at a time: caller, then callee, then data source. Stop when you find the cause. Do not map the whole import graph.
4. To see who uses something: `grep -rn "importedName" ROOT | cut -c1-220 | head -20`.
5. Check config only when evidence points to it (env variable name, route setup, dependency version). Grep for that single key.
6. Large files and SVG: never read in full. Use `head -c 600` or grep.

## Step 4: Answer

- State the cause, the file and line number, and the fix as a minimal patch, not a rewrite.
- List in one line which files you actually read, so the user sees the scope stayed small.
- If the cause is not found after tracing, say what you checked and ask for ONE specific extra detail (exact error, steps to reproduce, suspected file). Do not fall back to reading everything.
- If the fix touches many files or the user wants a full review, say it will use more of their limit and ask before widening the scope.

## Quick reference

| Need | Command |
|---|---|
| Files containing text | `grep -rln "text" ROOT \| head -20` |
| Matches with line numbers | `grep -rn "text" ROOT \| cut -c1-220 \| head -30` |
| Context around a match | `grep -n -C 8 "text" file` |
| Specific lines | `sed -n '40,90p' file` |
| File by name | `find ROOT -iname '*name*'` |
| Definition | `grep -rnE "(function\|def\|class) name" ROOT` |
| Who imports X | `grep -rn "from .*X\|require(.*X" ROOT \| head -20` |
