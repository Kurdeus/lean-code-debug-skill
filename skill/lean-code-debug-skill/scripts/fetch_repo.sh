#!/usr/bin/env bash
# lean-code-debug :: fetch_repo.sh
#
# Download a GitHub repository as an archive (no git history) and run explore.sh.
#
# Usage: fetch_repo.sh <owner/repo | https://github.com/owner/repo[...]> [branch|tag|commit]
# Env:   GITHUB_TOKEN   optional, enables private repos you have access to
set -u

INPUT="${1:-}"
REF="${2:-HEAD}"
if [ -z "$INPUT" ]; then
  echo "usage: fetch_repo.sh <owner/repo | github-url> [ref]" >&2
  exit 2
fi

SLUG="${INPUT#http://}"; SLUG="${SLUG#https://}"; SLUG="${SLUG#www.}"
SLUG="${SLUG#github.com/}"; SLUG="${SLUG%.git}"; SLUG="${SLUG%/}"
OWNER="$(printf '%s' "$SLUG" | cut -d/ -f1)"
REPO="$(printf '%s' "$SLUG" | cut -d/ -f2)"
if [ -z "$OWNER" ] || [ -z "$REPO" ]; then
  echo "error: could not parse owner/repo from: $INPUT" >&2
  exit 2
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP="${TMPDIR:-/tmp}/lean-code-debug-skill"
mkdir -p "$TMP"
ARCHIVE="$TMP/${OWNER}__${REPO}.zip"

if [ -n "${GITHUB_TOKEN:-}" ]; then
  curl -fsSL -H "Authorization: Bearer $GITHUB_TOKEN" -o "$ARCHIVE" \
    "https://api.github.com/repos/$OWNER/$REPO/zipball/$REF" || { echo "error: download failed" >&2; exit 1; }
else
  curl -fsSL -o "$ARCHIVE" "https://github.com/$OWNER/$REPO/archive/$REF.zip" \
    || { echo "error: download failed (private repo, wrong name, or no network access to github.com)" >&2; exit 1; }
fi

exec bash "$SCRIPT_DIR/explore.sh" "$ARCHIVE" "$TMP/${OWNER}__${REPO}"
