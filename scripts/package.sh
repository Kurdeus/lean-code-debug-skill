#!/usr/bin/env bash
# Build dist/lean-code-debug.skill (a zip with the skill folder at its root).
set -eu
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$HERE/dist/lean-code-debug-skill.skill"
mkdir -p "$HERE/dist"
rm -f "$OUT"
( cd "$HERE/skill" && zip -qr "$OUT" lean-code-debug-skill -x '*.DS_Store' )
echo "built: $OUT"
unzip -l "$OUT"
