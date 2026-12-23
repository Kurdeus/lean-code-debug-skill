#!/usr/bin/env bash
# lean-code-debug :: explore.sh
#
# Unpack a project (archive or directory) WITHOUT the junk, then print a compact
# overview. It never prints file contents.
#
# Usage:   explore.sh <archive|directory> [dest_dir]
# Formats: .zip  .tar  .tar.gz/.tgz  .tar.bz2  .tar.xz  .7z  .rar  or a directory
# Env:     LCD_EXTRA_EXCLUDE="dirname1 dirname2"   extra directory names to skip
#          LCD_KEEP="build target"                  default excludes to keep
#          LCD_TREE_DEPTH=3                        depth of the printed tree
set -u

SRC="${1:-}"
if [ -z "$SRC" ]; then
  echo "usage: explore.sh <archive|directory> [dest_dir]" >&2
  exit 2
fi
if [ ! -e "$SRC" ]; then
  echo "error: not found: $SRC" >&2
  exit 2
fi
DEST="${2:-${TMPDIR:-/tmp}/lean-code-debug-skill/project}"
DEPTH="${LCD_TREE_DEPTH:-3}"

# Directories that are dependencies, build output, caches or VCS data.
DIRS=(node_modules .git .svn .hg venv .venv __pycache__ .pytest_cache .mypy_cache
      .tox build dist .next .nuxt .svelte-kit .turbo .cache Pods .gradle target
      coverage .idea .vscode .dart_tool DerivedData __MACOSX)
# shellcheck disable=SC2206
[ -n "${LCD_EXTRA_EXCLUDE:-}" ] && DIRS+=(${LCD_EXTRA_EXCLUDE})

KEPT=()
for d in "${DIRS[@]}"; do
  case " ${LCD_KEEP:-} " in *" $d "*) ;; *) KEPT+=("$d") ;; esac
done
DIRS=("${KEPT[@]}")

TAR_EX=(); ZIP_EX=()
for d in "${DIRS[@]}"; do
  TAR_EX+=("--exclude=$d")
  ZIP_EX+=("*/$d/*" "$d/*")
done
TAR_EX+=("--exclude=.DS_Store")
ZIP_EX+=("*.DS_Store")

# DEST is wiped below: refuse anything that holds the source or the current dir.
mkdir -p "$DEST" || exit 1
DEST="$(cd "$DEST" && pwd -P)"
if [ -d "$SRC" ]; then SRC_DIR="$(cd "$SRC" && pwd -P)"; else SRC_DIR="$(cd "$(dirname "$SRC")" && pwd -P)"; fi
for keep in "$SRC_DIR" "$(pwd -P)" "${HOME:-/}"; do
  case "$keep/" in
    "${DEST%/}/"*) echo "error: unsafe destination, would delete: $keep" >&2; exit 2 ;;
  esac
done
rm -rf "$DEST"
mkdir -p "$DEST"

# Reads file paths, prints each excluded directory found in them.
skipped_dirs() {
  awk -v names="${DIRS[*]}" '
    BEGIN { n = split(names, a, " "); for (i = 1; i <= n; i++) ex[a[i]] = 1 }
    { sub(/^\.\//, ""); m = split($0, p, "/"); path = ""
      for (i = 1; i < m; i++) { path = path p[i] "/"; if (p[i] in ex) { print path; break } } }
  ' | sort -u
}
SKIPPED=""

extract_failed() { echo "error: could not extract $SRC ($1)" >&2; exit 1; }

if [ -d "$SRC" ]; then
  command -v tar >/dev/null 2>&1 || extract_failed "tar is required to copy a directory"
  SKIPPED="$(cd "$SRC" && find . -type d | sed 's#$#/#' | skipped_dirs)"
  tar -C "$SRC" -cf - "${TAR_EX[@]}" . | tar -C "$DEST" -xf - || extract_failed "copy failed"
else
  case "$SRC" in
    *.zip|*.ZIP)
      command -v unzip >/dev/null 2>&1 || extract_failed "unzip not installed"
      SKIPPED="$(unzip -Z1 "$SRC" 2>/dev/null | skipped_dirs)"
      unzip -q -o "$SRC" -d "$DEST" -x "${ZIP_EX[@]}" >/dev/null 2>&1
      rc=$?
      # unzip returns 1 for warnings (still extracted); >1 is a real failure
      [ "$rc" -le 1 ] || extract_failed "unzip exit code $rc"
      ;;
    *.tar|*.tar.gz|*.tgz|*.tar.bz2|*.tbz2|*.tar.xz|*.txz)
      SKIPPED="$(tar -tf "$SRC" 2>/dev/null | skipped_dirs)"
      tar -xf "$SRC" -C "$DEST" "${TAR_EX[@]}" || extract_failed "tar failed"
      ;;
    *.7z)
      if   command -v 7z  >/dev/null 2>&1; then 7z  x -y -bso0 -bsp0 -o"$DEST" "$SRC" >/dev/null || extract_failed "7z failed"
      elif command -v 7zz >/dev/null 2>&1; then 7zz x -y -bso0 -bsp0 -o"$DEST" "$SRC" >/dev/null || extract_failed "7zz failed"
      elif command -v 7za >/dev/null 2>&1; then 7za x -y -o"$DEST" "$SRC" >/dev/null || extract_failed "7za failed"
      else extract_failed "no 7z tool installed (try: apt-get install p7zip-full)"; fi
      ;;
    *.rar)
      if   command -v unrar >/dev/null 2>&1; then unrar x -idq -o+ "$SRC" "$DEST/" || extract_failed "unrar failed"
      elif command -v 7z    >/dev/null 2>&1; then 7z x -y -bso0 -bsp0 -o"$DEST" "$SRC" >/dev/null || extract_failed "7z failed"
      else extract_failed "no rar tool installed (try: apt-get install unrar)"; fi
      ;;
    *)
      extract_failed "unsupported format (use zip, tar, tar.gz, tgz, tar.bz2, tar.xz, 7z, rar, or a directory)"
      ;;
  esac
fi

# Second pass: drop excluded directories (needed for 7z/rar, harmless otherwise)
case "$SRC" in
  *.7z|*.rar) [ -d "$SRC" ] || SKIPPED="$(cd "$DEST" && find . -type d | sed 's#$#/#' | skipped_dirs)" ;;
esac
for d in "${DIRS[@]}"; do
  find "$DEST" -type d -name "$d" -prune -exec rm -rf {} + 2>/dev/null
done

# Drop minified/map/log files and binaries. Lock files are KEPT (needed for
# dependency work). SVG is KEPT too (text, may be part of the app).
find "$DEST" -type f \( \
  -name '*.min.js' -o -name '*.min.css' -o -name '*.map' -o -name '*.log' -o -name '*.pyc' -o \
  -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.webp' -o \
  -iname '*.ico' -o -iname '*.bmp' -o -iname '*.mp4' -o -iname '*.mov' -o -iname '*.avi' -o \
  -iname '*.mp3' -o -iname '*.wav' -o -iname '*.pdf' -o -iname '*.woff' -o -iname '*.woff2' -o \
  -iname '*.ttf' -o -iname '*.otf' -o -iname '*.eot' -o -iname '*.jar' -o -iname '*.class' -o \
  -iname '*.so' -o -iname '*.dll' -o -iname '*.exe' -o -iname '*.zip' -o -iname '*.db' -o \
  -iname '*.sqlite' -o -iname '*.DS_Store' \) -delete 2>/dev/null

# If the archive has a single top-level folder, use it as the project root
ROOT="$DEST"
COUNT="$(find "$DEST" -mindepth 1 -maxdepth 1 | wc -l | tr -d ' ')"
if [ "$COUNT" -eq 1 ]; then
  ONE="$(find "$DEST" -mindepth 1 -maxdepth 1)"
  [ -d "$ONE" ] && ROOT="$ONE"
fi

echo "ROOT: $ROOT"
echo "TOTAL FILES KEPT: $(find "$ROOT" -type f | wc -l | tr -d ' ')"
echo
if command -v rg >/dev/null 2>&1; then echo "rg: available"; else echo "rg: not found (use grep -rn)"; fi
if [ -n "$SKIPPED" ]; then
  echo
  echo "== Skipped directories (max 15; restore with LCD_KEEP=\"name\") =="
  printf '%s\n' "$SKIPPED" | head -15
  total="$(printf '%s\n' "$SKIPPED" | wc -l | tr -d ' ')"
  [ "$total" -gt 15 ] && echo "... and $((total - 15)) more"
fi
echo
echo "== Files by extension (top 10) =="
find "$ROOT" -type f | sed -n 's/.*\.\([A-Za-z0-9]\{1,8\}\)$/\1/p' | sort | uniq -c | sort -rn | head -10
echo
echo "== Tree (depth $DEPTH, max 80 entries) =="
( cd "$ROOT" && find . -maxdepth "$DEPTH" -not -name '.' | sort | head -80 )
echo
echo "== Config / entry files (names only) =="
find "$ROOT" -maxdepth 3 -type f \( \
  -name 'package.json' -o -name 'requirements*.txt' -o -name 'pyproject.toml' -o -name 'setup.py' -o \
  -name 'pom.xml' -o -name 'build.gradle*' -o -name 'pubspec.yaml' -o -name 'Cargo.toml' -o \
  -name 'go.mod' -o -name 'composer.json' -o -name 'Gemfile' -o -name 'tsconfig.json' -o \
  -name 'next.config.*' -o -name 'vite.config.*' -o -name 'Dockerfile' -o -name 'docker-compose*' -o \
  -name 'main.*' -o -name 'index.*' -o -name 'app.*' -o -name 'App.*' -o -name 'manage.py' -o \
  -name 'NOTES.md' -o -name 'README*' \) | sed "s#^$ROOT/##" | sort | head -30
echo
echo "== Large files (>100KB): do NOT read in full =="
find "$ROOT" -type f -size +100k -exec du -h {} + 2>/dev/null | sort -rh | head -10 | sed "s#$ROOT/##"
echo
echo "Secret-like files present (never print them): $(find "$ROOT" -maxdepth 3 -type f \( -name '.env*' -o -name '*.pem' -o -name '*.key' \) | wc -l | tr -d ' ')"
