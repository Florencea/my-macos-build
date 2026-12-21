#!/usr/bin/env bash
# Bump Android Edge User Agent version in README.md, commit, and push
# Usage: ./scripts/bump-edge-ua.sh
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$(realpath "$0")")/.." && pwd)"
README_FILE="$REPO_DIR/README.md"

if [[ ! -f "$README_FILE" ]]; then
  printf "Error: README.md not found at %s\n" "$README_FILE" >&2
  exit 1
fi

if [[ -n "$(git -C "$REPO_DIR" status --porcelain -- README.md)" ]]; then
  printf "Error: README.md has uncommitted changes; commit or stash them first.\n" >&2
  exit 1
fi

CURRENT_VERSION="$(
  awk '
    /Chrome\/[0-9]+\.0\.0\.0 Mobile Safari\/537\.36 EdgA\/[0-9]+\.0\.0\.0/ {
      line = $0
      sub(/^.*Chrome\//, "", line)
      sub(/\.0\.0\.0.*$/, "", line)
      chrome_ver = line

      line = $0
      sub(/^.*EdgA\//, "", line)
      sub(/\.0\.0\.0.*$/, "", line)
      edga_ver = line

      if (chrome_ver != edga_ver) {
        exit 2
      }
      count++
      ver = chrome_ver
    }
    END {
      if (count != 1) {
        exit 1
      }
      print ver
    }
  ' "$README_FILE"
)"

NEXT_VERSION="$((10#$CURRENT_VERSION + 1))"

TMP_FILE="$(mktemp -t bump_edge_ua.XXXXXX)"
trap 'rm -f "$TMP_FILE"' EXIT

awk -v cur="$CURRENT_VERSION" -v nxt="$NEXT_VERSION" '
  BEGIN {
    old_chrome_re = "Chrome/" cur "\\.0\\.0\\.0"
    new_chrome = "Chrome/" nxt ".0.0.0"
    old_edga_re = "EdgA/" cur "\\.0\\.0\\.0"
    new_edga = "EdgA/" nxt ".0.0.0"
    replaced = 0
  }
  /Chrome\/[0-9]+\.0\.0\.0 Mobile Safari\/537\.36 EdgA\/[0-9]+\.0\.0\.0/ {
    if (sub(old_chrome_re, new_chrome) == 1 && sub(old_edga_re, new_edga) == 1) {
      replaced++
    }
  }
  { print }
  END {
    if (replaced != 1) {
      exit 1
    }
  }
' "$README_FILE" >"$TMP_FILE"

cat "$TMP_FILE" >"$README_FILE"

git -C "$REPO_DIR" add -- README.md
git -C "$REPO_DIR" commit -q -m "docs(readme): bump Android Edge UA version to $NEXT_VERSION" -- README.md
git -C "$REPO_DIR" push -q

printf "Updated Android Edge UA in README.md: %s -> %s\n" "$CURRENT_VERSION" "$NEXT_VERSION"
