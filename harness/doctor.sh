#!/usr/bin/env bash
# Show what is set up for coding agents on this computer. Reads only.
set -uo pipefail

row() { printf '%-22s %s\n' "$1" "$2"; }
version() { if command -v "$1" >/dev/null 2>&1; then "$@" 2>/dev/null | head -n 1; else echo "missing"; fi; }

claude_dir=${CLAUDE_CONFIG_DIR:-$HOME/.claude}
codex_dir=${CODEX_HOME:-$HOME/.codex}
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

for tool in claude codex git jq uv bun shellcheck; do row "$tool" "$(version "$tool" --version | sed 's/^ShellCheck.*/installed/')"; done
row "pw-play" "$(command -v pw-play || echo missing)"

gstack() { if [[ -f $1/VERSION ]]; then cat "$1/VERSION"; else echo "not installed"; fi; }
row "gstack (claude)" "$(gstack "$claude_dir/skills/gstack")"

sound() {
  local dir=$1 settings=$2
  if ! grep -q 'hooks/notify-sound.sh' "$settings" 2>/dev/null; then echo "not installed: make sound-install"
  elif ! cmp -s "$here/sound/notify-sound.sh" "$dir/hooks/notify-sound.sh"; then echo "outdated: make sound-install"
  else echo "installed; last event: $(grep -v ' check-0' "$dir/hooks/notify-sound.log" 2>/dev/null | tail -n 1 | grep . || echo none)"; fi
}
row "sound (claude)" "$(sound "$claude_dir" "$claude_dir/settings.json")"
row "sound (codex)" "$(sound "$codex_dir" "$codex_dir/hooks.json")"
