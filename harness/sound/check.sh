#!/usr/bin/env bash
# Play both sounds through the installed hook scripts and show the log lines. A log line does not
# prove that a sound was audible: listen for "done", then "question", once per agent.
set -euo pipefail

for agent in claude codex; do
  case $agent in
    claude) dir=${CLAUDE_CONFIG_DIR:-$HOME/.claude} question=AskUserQuestion ;;
    codex) dir=${CODEX_HOME:-$HOME/.codex} question=request_user_input ;;
  esac
  hook=$dir/hooks/notify-sound.sh
  [[ -x $hook ]] || { echo "$agent: not installed"; continue; }
  run() { env -u CLAUDE_CODE_ENTRYPOINT AGENT_SOUND_SETTLE=0 "$hook" "$agent"; }
  echo '{"hook_event_name":"Stop","session_id":"check-01","background_tasks":[]}' | run
  sleep 1
  echo '{"hook_event_name":"PreToolUse","session_id":"check-02","tool_name":"'"$question"'"}' | run
  echo "$agent:"
  tail -n 2 "$dir/hooks/notify-sound.log"
done
