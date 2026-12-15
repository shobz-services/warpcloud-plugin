#!/bin/sh
# Prints the file list WarpCloud's `upload` tool needs, as JSON:
#   [{"path": "site/index.html", "size": 1234, "sha256": "ab12..."}, ...]
# Usage: scripts/hash-files.sh <folder-or-file> [more...]
# Run it from the folder you will run upload's send command from, so the
# paths match. Skips .git, node_modules, .env files and hidden files.
set -eu

if [ "$#" -eq 0 ]; then
  echo "usage: $0 <folder-or-file> [more...]" >&2
  exit 2
fi

if command -v sha256sum >/dev/null 2>&1; then
  hash() { sha256sum "$1" | cut -d' ' -f1; }
elif command -v shasum >/dev/null 2>&1; then
  hash() { shasum -a 256 "$1" | cut -d' ' -f1; }
else
  echo "Needs sha256sum or shasum." >&2
  exit 1
fi

find "$@" -type f \
  -not -path '*/.git/*' -not -path '*/node_modules/*' \
  -not -name '.env' -not -name '.env.*' -not -name '.DS_Store' \
  -not -path '*/.*' | LC_ALL=C sort | {
  count=0
  printf '['
  while IFS= read -r f; do
    p=${f#./}
    size=$(wc -c < "$f" | tr -d ' ')
    sum=$(hash "$f")
    esc=$(printf '%s' "$p" | sed 's/\\/\\\\/g; s/"/\\"/g')
    if [ "$count" -gt 0 ]; then printf ','; fi
    printf '\n  {"path": "%s", "size": %s, "sha256": "%s"}' "$esc" "$size" "$sum"
    count=$((count + 1))
  done
  printf '\n]\n'
  echo "$count file(s)." >&2
}
