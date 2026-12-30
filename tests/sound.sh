#!/usr/bin/env bash
# Check the decisions of the sound hook and the settings merge, with a stub player and a scratch home.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
export AGENT_SOUND_PLAYER=true AGENT_SOUND_SETTLE=0
unset CLAUDE_CODE_ENTRYPOINT CLAUDE_CONFIG_DIR CODEX_HOME AGENT_SOUND_OFF
failed=0

# expect <agent> <text in the last log line> <hook JSON>
expect() {
  local line
  export AGENT_SOUND_LOG=$TMP/log
  printf '%s' "$3" | "$ROOT/harness/sound/notify-sound.sh" "$1"
  line=$(tail -n 1 "$TMP/log")
  if [[ $line == *"$2"* ]]; then echo "ok   $1: $2"; else echo "FAIL $1: want '$2', got '$line'"; failed=1; fi
}

idle='"background_tasks":[]'
busy='"background_tasks":[{"type":"shell","description":"build"}]'
expect claude 'PLAY: question tool AskUserQuestion' '{"hook_event_name":"PreToolUse","session_id":"s1","tool_name":"AskUserQuestion"}'
expect claude 'silent: question already' '{"hook_event_name":"Notification","session_id":"s1","notification_type":"permission_prompt"}'
expect claude 'PLAY: permission_prompt' '{"hook_event_name":"Notification","session_id":"s2","notification_type":"permission_prompt"}'
expect claude 'PLAY: finished' '{"hook_event_name":"Stop","session_id":"s3","last_assistant_message":"Is it done? Yes.",'"$idle}"
expect claude 'PLAY: the answer ends with a question' '{"hook_event_name":"Stop","session_id":"s3","last_assistant_message":"Done.\n\n**Do you want `x`?**\n",'"$idle}"
expect claude 'PLAY: the answer ends with a question' '{"hook_event_name":"Stop","session_id":"s3","last_assistant_message":"Which one?",'"$busy}"
expect claude 'silent: background: ["shell:build"]' '{"hook_event_name":"Stop","session_id":"s3","last_assistant_message":"Running.",'"$busy}"
expect claude 'silent: background' '{"hook_event_name":"Stop","session_id":"s3"}'
expect claude 'silent: subagent error' '{"hook_event_name":"StopFailure","session_id":"s3","agent_id":"a"}'
CLAUDE_CODE_ENTRYPOINT=sdk-cli expect claude 'silent: headless' '{"hook_event_name":"Stop","session_id":"s3",'"$idle}"
echo '{"type":"assistant","timestamp":"2999-01-01T00:00:00.000Z"}' >"$TMP/resumed.jsonl"
expect claude 'silent: work resumed' '{"hook_event_name":"Stop","session_id":"s3","transcript_path":"'"$TMP"'/resumed.jsonl",'"$idle}"

echo '{"type":"turn_context","payload":{"turn_id":"t","approvals_reviewer":"auto_review"}}' >"$TMP/auto.jsonl"
echo '{"type":"session_meta","payload":{"source":"exec"}}' >"$TMP/exec.jsonl"
echo '{"type":"session_meta","payload":{"source":{"subagent":{"other":"guardian"}}}}' >"$TMP/sub.jsonl"
expect codex 'PLAY: question tool request_user_input_async' '{"hook_event_name":"PreToolUse","session_id":"c1","tool_name":"request_user_input_async"}'
expect codex 'PLAY: finished' '{"hook_event_name":"Stop","session_id":"c1","last_assistant_message":null}'
expect codex 'PLAY: the answer ends with a question' '{"hook_event_name":"Stop","session_id":"c1","last_assistant_message":"Continue?"}'
expect codex 'PLAY: permission Bash' '{"hook_event_name":"PermissionRequest","session_id":"c1","tool_name":"Bash"}'
expect codex 'silent: approval handled by auto_review' '{"hook_event_name":"PermissionRequest","session_id":"c1","turn_id":"t","transcript_path":"'"$TMP"'/auto.jsonl"}'
expect codex 'silent: headless' '{"hook_event_name":"Stop","session_id":"c1","transcript_path":"'"$TMP"'/exec.jsonl"}'
expect codex 'silent: headless' '{"hook_event_name":"Stop","session_id":"c1","transcript_path":"'"$TMP"'/sub.jsonl"}'

# The merge keeps foreign settings, replaces old entries, is repeatable and can be undone.
export HOME=$TMP/home
mkdir -p "$HOME/.claude" "$HOME/.codex"
echo '{"model":"m","hooks":{"Stop":[{"hooks":[{"command":"other"}]},{"hooks":[{"command":"~/.claude/hooks/notify-sound.sh"}]}]}}' >"$HOME/.claude/settings.json"
check() { if eval "$2" >/dev/null; then echo "ok   $1"; else echo "FAIL $1"; failed=1; fi; }
"$ROOT/harness/sound/install.sh" claude codex >/dev/null
settings=$HOME/.claude/settings.json
check "merge keeps other settings" "jq -e '.model == \"m\" and .hooks.Stop[0].hooks[0].command == \"other\" and (.hooks.Stop | length) == 2' $settings"
check "merge adds the question hook" "jq -e '.hooks.PreToolUse[0].matcher | test(\"AskUserQuestion\")' $settings"
check "codex hooks written" "jq -e '.hooks | keys == [\"PermissionRequest\", \"PreToolUse\", \"Stop\"]' $HOME/.codex/hooks.json"
again=$("$ROOT/harness/sound/install.sh" claude codex)
check "second install changes nothing" "[[ \$(grep -c 'up to date' <<<'$again') == 2 ]]"
"$ROOT/harness/sound/install.sh" remove claude >/dev/null
check "remove leaves only other hooks" "jq -e '.hooks == {Stop: [{hooks: [{command: \"other\"}]}]}' $settings"

exit "$failed"
