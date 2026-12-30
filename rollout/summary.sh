#!/usr/bin/env bash
# Summarize one agent run from its local transcript: what the user asked, which tools ran and how it
# ended. Reads only; transcripts can hold private data, so nothing is written or sent.
#   rollout/summary.sh [claude|codex|<transcript.jsonl>]     default: newest run of either agent
set -euo pipefail

CLAUDE_RUNS=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects
CODEX_RUNS=${CODEX_HOME:-$HOME/.codex}/sessions
case "${1:-}" in
  claude) dirs=("$CLAUDE_RUNS") ;;
  codex) dirs=("$CODEX_RUNS") ;;
  "") dirs=("$CLAUDE_RUNS" "$CODEX_RUNS") ;;
  *) dirs=() file=$1 ;;
esac
if ((${#dirs[@]} > 0)); then
  # Subagent transcripts lie deeper in the Claude directory; skip them.
  file=$(find "${dirs[@]}" -name '*.jsonl' -not -path '*/subagents/*' -printf '%T@ %p\n' 2>/dev/null |
    sort -n | tail -n 1 | cut -d' ' -f2-)
fi
[[ -r "${file:-}" ]] || { echo "ERROR: no transcript found." >&2; exit 1; }

echo "Transcript: $file"
# Both formats become {t, kind: prompt|tool|answer|meta, v}; damaged lines are skipped.
jq -Rr 'fromjson? | .timestamp as $t
  | if .type == "session_meta" then {t: $t, kind: "meta", v: .payload.cwd}
    elif .type == "event_msg" and .payload.type == "task_complete" then
      {t: $t, kind: "answer", v: .payload.last_agent_message}
    elif .type == "event_msg" and .payload.item.type? == "UserMessage" then
      {t: $t, kind: "prompt", v: ([.payload.item.content[]?.text // empty] | join(" "))}
    elif .type == "response_item" and (.payload.type | IN("function_call", "custom_tool_call")) then
      {t: $t, kind: "tool", v: .payload.name}
    elif .type == "user" and (.isMeta | not) and (.message.content | type == "string") then
      {t: $t, kind: "prompt", v: .message.content}, {t: $t, kind: "meta", v: .cwd}
    elif .type == "user" and (.isMeta | not) then
      (.message.content[]? | select(.type == "text") | {t: $t, kind: "prompt", v: .text})
    elif .type == "assistant" then
      (.message.content[]?
        | if .type == "tool_use" then {t: $t, kind: "tool", v: .name}
          elif .type == "text" then {t: $t, kind: "answer", v: .text} else empty end)
    else empty end | select(.v) | tojson' "$file" |
  jq -rs 'def line($n): gsub("\\s+"; " ") | if length > $n then .[:$n] + "..." else . end;
    if length == 0 then "No turns found." else
      "Directory:  \(map(select(.kind == "meta").v)[0] // "unknown")",
      "Time (UTC): \(map(.t // empty) | "\(min) - \(max)")",
      "", "Asked:", (.[] | select(.kind == "prompt") | "- " + (.v | line(160))),
      "", "Tools:", (map(select(.kind == "tool").v) | group_by(.) | sort_by(-length)[]
        | "- \(length)x \(.[0])"),
      "", "Ended with:", (map(select(.kind == "answer").v)[-1] // "no answer" | line(600))
    end'
