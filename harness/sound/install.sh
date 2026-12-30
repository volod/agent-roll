#!/usr/bin/env bash
# Install or remove the sound hooks for the current user. Other settings and hooks stay, and a second
# run changes nothing. A changed settings file is backed up beside itself first.
#   harness/sound/install.sh [install|remove] [claude|codex ...]     default: every installed agent
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NAME=notify-sound.sh
ACTION=install
case "${1:-}" in install | remove) ACTION=$1; shift ;; esac
AGENTS=("$@")
if ((${#AGENTS[@]} == 0)); then
  for agent in claude codex; do
    if command -v "$agent" >/dev/null 2>&1; then AGENTS+=("$agent"); fi
  done
fi
((${#AGENTS[@]} > 0)) || { echo "ERROR: neither claude nor codex is installed." >&2; exit 1; }
for tool in jq pw-play; do
  command -v "$tool" >/dev/null 2>&1 ||
    { echo "ERROR: $tool is missing. See docs/agent-sound-notification.md." >&2; exit 1; }
done

update() {
  local agent=$1 dir settings events new
  case $agent in
    claude) dir=${CLAUDE_CONFIG_DIR:-$HOME/.claude} settings=$dir/settings.json ;;
    codex) dir=${CODEX_HOME:-$HOME/.codex} settings=$dir/hooks.json ;;
    *) echo "ERROR: unknown agent '$agent'." >&2; return 1 ;;
  esac
  mkdir -p "$dir/hooks"
  [[ -f $settings ]] || echo '{}' >"$settings"
  events='{}'
  if [[ $ACTION == install ]]; then
    install -m 755 "$HERE/$NAME" "$dir/hooks/$NAME"
    events=$(jq --arg agent "$agent" '.[$agent]' "$HERE/hooks.json")
  fi
  new=$(mktemp "$settings.XXXXXX")
  jq --argjson events "$events" --arg command "$dir/hooks/$NAME $agent" --arg name "hooks/$NAME" '
    .hooks = ((.hooks // {})
      | map_values(map(select(any(.hooks[]?; (.command // "") | contains($name)) | not)))
      | reduce ($events | to_entries[]) as $e (.;
          .[$e.key] += [(if $e.value then {matcher: $e.value} else {} end)
            + {hooks: [{type: "command", command: $command, async: true, timeout: 30}]}])
      | with_entries(select(.value != [])))' "$settings" >"$new"
  if cmp -s <(jq -S . "$settings") <(jq -S . "$new")
  then
    echo "$agent: $settings is up to date."
  else
    cp -p "$settings" "$settings.bak-sound-$(date +%Y%m%d%H%M%S)"
    cat "$new" >"$settings"
    echo "$agent: updated $settings (backup beside it)."
    if [[ $agent == codex && $ACTION == install ]]; then
      echo "codex: now restart Codex, run /hooks and trust the $NAME entries. Until then it stays silent."
    fi
  fi
  rm -f "$new"
  if [[ $ACTION == remove ]]; then rm -f "$dir/hooks/$NAME" "$dir/hooks/${NAME%.sh}.log"; fi
}

for agent in "${AGENTS[@]}"; do update "$agent"; done
