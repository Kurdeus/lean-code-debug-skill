#!/usr/bin/env bash
# Self-contained tests for explore.sh. No network needed.
# Usage: bash tests/run_tests.sh
set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXPLORE="$HERE/../skill/lean-code-debug-skill/scripts/explore.sh"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

PASS=0; FAIL=0
ok()   { PASS=$((PASS+1)); echo "  ok   - $1"; }
fail() { FAIL=$((FAIL+1)); echo "  FAIL - $1"; }
check() { # check "<description>" <command...>
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then ok "$desc"; else fail "$desc"; fi
}

# ---------- build a fixture project ----------
P="$WORK/fixture/my app"            # note the space in the name on purpose
mkdir -p "$P/src/auth" "$P/node_modules/dep" "$P/.git" "$P/dist" "$P/assets"
echo '{"name":"demo"}'                         > "$P/package.json"
echo 'lockfile-content'                        > "$P/package-lock.json"
echo 'export function login(){ throw new Error("Invalid token") }' > "$P/src/auth/login.js"
echo 'import "./auth/login"'                   > "$P/src/index.js"
echo 'module.exports = 1'                      > "$P/node_modules/dep/index.js"
echo 'ref: refs/heads/main'                    > "$P/.git/HEAD"
echo 'bundle'                                  > "$P/dist/bundle.js"
echo 'fake-png'                                > "$P/assets/logo.png"
echo '<svg xmlns="http://www.w3.org/2000/svg"></svg>' > "$P/assets/icon.svg"
echo 'API_SECRET=super-secret-value'           > "$P/.env"

verify() { # verify <label> <dest>
  local label="$1" dest="$2" out="$WORK/out-$1.txt"
  echo "[$label]"
  bash "$EXPLORE" "$3" "$dest" > "$out" 2>&1
  check "$label: exits 0"                         test $? -eq 0
  check "$label: keeps src/auth/login.js"         bash -c "find '$dest' -path '*src/auth/login.js' | grep -q ."
  check "$label: keeps package.json"              bash -c "find '$dest' -name package.json | grep -q ."
  check "$label: keeps svg"                       bash -c "find '$dest' -name icon.svg | grep -q ."
  check "$label: drops node_modules"              bash -c "! find '$dest' -name node_modules | grep -q ."
  check "$label: drops .git"                      bash -c "! find '$dest' -name .git | grep -q ."
  check "$label: drops dist"                      bash -c "! find '$dest' -type d -name dist | grep -q ."
  check "$label: reports rg availability"         grep -q '^rg: ' "$out"
  check "$label: reports skipped node_modules"    grep -q 'node_modules/$' "$out"
  check "$label: reports skipped dist"            grep -q 'dist/$' "$out"
  check "$label: keeps lock file"                 bash -c "find '$dest' -name package-lock.json | grep -q ."
  check "$label: drops png"                       bash -c "! find '$dest' -name logo.png | grep -q ."
  check "$label: never prints file contents"      bash -c "! grep -q 'Invalid token' '$out'"
  check "$label: never prints secrets"            bash -c "! grep -q 'super-secret-value' '$out'"
  check "$label: reports secret-like file count"  grep -q 'Secret-like files present (never print them): 1' "$out"
  check "$label: lists package.json as config"    grep -q 'package.json' "$out"
}

# ---------- zip ----------
( cd "$WORK/fixture" && zip -qr "$WORK/app.zip" "my app" )
verify zip "$WORK/d-zip" "$WORK/app.zip"

# ---------- tar.gz ----------
( cd "$WORK/fixture" && tar -czf "$WORK/app.tar.gz" "my app" )
verify tar.gz "$WORK/d-tgz" "$WORK/app.tar.gz"

# ---------- plain directory ----------
verify dir "$WORK/d-dir" "$WORK/fixture"

# ---------- error handling ----------
echo "[errors]"
bash "$EXPLORE" "$WORK/does-not-exist.zip" "$WORK/d-x" >/dev/null 2>&1
check "missing input exits non-zero"      test $? -ne 0
echo "not an archive" > "$WORK/file.txt"
bash "$EXPLORE" "$WORK/file.txt" "$WORK/d-y" >/dev/null 2>&1
check "unsupported format exits non-zero" test $? -ne 0
bash "$EXPLORE" >/dev/null 2>&1
check "no arguments exits non-zero"       test $? -ne 0

# ---------- unsafe destination ----------
bash "$EXPLORE" "$WORK/app.zip" "$WORK" >/dev/null 2>&1
check "destination containing the source is refused" test $? -ne 0
check "source survives a refused destination"        test -f "$WORK/app.zip"

# ---------- keep a default exclude ----------
LCD_KEEP="dist" bash "$EXPLORE" "$WORK/app.zip" "$WORK/d-keep" >/dev/null 2>&1
check "LCD_KEEP restores a default exclude" bash -c "find '$WORK/d-keep' -name bundle.js | grep -q ."

# ---------- extra exclude ----------
echo "[env]"
mkdir -p "$P/legacy"; echo 'old' > "$P/legacy/old.js"
LCD_EXTRA_EXCLUDE="legacy" bash "$EXPLORE" "$WORK/fixture" "$WORK/d-extra" >/dev/null 2>&1
check "LCD_EXTRA_EXCLUDE skips the directory" bash -c "! find '$WORK/d-extra' -type d -name legacy | grep -q ."

echo
echo "passed: $PASS  failed: $FAIL"
[ "$FAIL" -eq 0 ]
