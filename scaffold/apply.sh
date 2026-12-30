#!/usr/bin/env bash
# Add the shared agent files to an existing Git repository. Existing files are never overwritten.
#   scaffold/apply.sh <repository>     (HELPERS_TEMPLATE=<git url or path>)
# Rules and adapters come from this directory. The owner helpers come from the agent-py template,
# which owns them; later, `make helpers-sync` in the target updates them.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="${HELPERS_TEMPLATE:-https://github.com/volod/agent-py.git}"
[[ -n "${1:-}" ]] || { echo "Usage: scaffold/apply.sh <repository>" >&2; exit 1; }
TARGET="$(git -C "$1" rev-parse --show-toplevel)" || exit 1

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
git clone --quiet --depth 1 "$SOURCE" "$TMP/template" 2>/dev/null ||
  { echo "ERROR: cannot clone $SOURCE." >&2; exit 1; }

add() {
  local from=$1 file=$2
  if [[ -e "$TARGET/$file" || -L "$TARGET/$file" ]]; then
    echo "keep  $file"
  else
    mkdir -p "$(dirname "$TARGET/$file")"
    cp -p "$from/$file" "$TARGET/$file"
    echo "add   $file"
  fi
}

for file in AGENTS.md CLAUDE.md GEMINI.md; do add "$HERE" "$file"; done
while IFS= read -r file; do
  add "$TMP/template" "$file"
done < <(git -C "$TMP/template" ls-files -- scripts/human make/human.mk)

echo
echo "Next, in $TARGET:"
echo "- replace the <placeholders> in AGENTS.md"
echo "- include make/human.mk in the root Makefile before its other targets, as agent-py does"
