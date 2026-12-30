#!/usr/bin/env bash
# Play a sound when Claude Code or Codex needs the user. Usage, as a hook: notify-sound.sh <claude|codex>
# Reads the hook JSON on stdin.
#   PreToolUse        -> "question" sound at once (the hook config matches only the question tools)
#   Stop              -> "question" sound if the answer ends with a question, else "done" sound;
#                        silent if work goes on by itself
#   StopFailure       -> "question" sound, the turn died on an API error (Claude Code only)
#   PermissionRequest -> "question" sound, unless an automatic reviewer decides (Codex only)
#   Notification      -> "question" sound, unless the same question already played one (Claude Code only)
# Stdout stays empty: both agents parse it as a hook decision.
# Every decision is logged to notify-sound.log beside this script.
# Overrides: AGENT_SOUND_OFF=1, AGENT_SOUND_DONE, AGENT_SOUND_QUESTION (files), AGENT_SOUND_VOLUME
# (of the question sound), AGENT_SOUND_SETTLE (s), AGENT_SOUND_PLAYER, AGENT_SOUND_LOG
set -u

AGENT=${1:-claude}
SOUNDS=/usr/share/sounds/freedesktop/stereo
DONE_SOUND=${AGENT_SOUND_DONE:-$SOUNDS/complete.oga}
# Not window-question.oga: it peaks at -20 dB, 17 dB below complete.oga, and is easily missed.
QUESTION_SOUND=${AGENT_SOUND_QUESTION:-$SOUNDS/phone-incoming-call.oga}
QUESTION_VOLUME=${AGENT_SOUND_VOLUME:-0.6}
PLAYER=${AGENT_SOUND_PLAYER:-pw-play}
SETTLE_SECONDS=${AGENT_SOUND_SETTLE:-4}
LOG=${AGENT_SOUND_LOG:-$(dirname "$0")/notify-sound.log}
LOG_MAX_LINES=500
# Claude Code sends permission_prompt about 6 seconds after it shows a question.
REPEAT_SECONDS=10

started=$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)
input=$(cat)
field() { jq -r "$1 // empty" <<<"$input" 2>/dev/null; }
event=$(field .hook_event_name)
transcript=$(field .transcript_path)
session=$(field .session_id)
# Codex session IDs start with a timestamp, so only their end tells sessions apart.
if [[ $AGENT == codex ]]; then session=${session: -8}; else session=${session:0:8}; fi

log() {
  printf '%s %s %s %s\n' "$(date '+%F %T')" "$session" "$event" "$1" >>"$LOG"
  if (($(wc -l <"$LOG") > LOG_MAX_LINES)); then
    tail -n $((LOG_MAX_LINES / 2)) "$LOG" >"$LOG.$$" && mv "$LOG.$$" "$LOG"
  fi
}
silent() { log "silent: $1"; exit 0; }
play() {
  local file=$1 volume=$2 options=()
  [[ $PLAYER == pw-play ]] && options=(--volume "$volume")
  log "PLAY: $3"
  "$PLAYER" "${options[@]}" "$file" >/dev/null 2>&1 || log "ERROR: $PLAYER failed for $file"
  exit 0
}
play_done() { play "$DONE_SOUND" 1.0 "$1"; }
play_question() { play "$QUESTION_SOUND" "$QUESTION_VOLUME" "$1"; }

# True when the last line of the answer is a question, also inside Markdown emphasis or quotes.
asks() {
  field .last_assistant_message | grep -v '^[[:space:]]*$' | tail -n 1 |
    grep -qE "[?][])*_\`\"'[:space:]]*$"
}

# True when this session played the sound of a question tool within REPEAT_SECONDS.
just_asked() {
  local last
  last=$(grep -F " $session " "$LOG" 2>/dev/null | tail -n 1)
  [[ $last == *"PLAY: question tool"* ]] &&
    (($(date +%s) - $(date -d "${last:0:19}" +%s) <= REPEAT_SECONDS))
}

# True when a new turn or more model work was written after this hook started.
resumed() {
  local work='.type == "user" or .type == "assistant"'
  [[ $AGENT == codex ]] &&
    work='.payload.type? | IN("task_started", "reasoning", "function_call", "custom_tool_call")'
  [[ -r $transcript ]] || return 1
  tail -n 100 "$transcript" | jq -Rne --arg t "$started" \
    "[inputs | fromjson? | select((.timestamp // \"\") > \$t) | select($work)] | length > 0" \
    >/dev/null 2>&1
}

# Runs without a person at a prompt.
unattended() {
  if [[ $AGENT == claude ]]; then
    [[ ${CLAUDE_CODE_ENTRYPOINT:-} == sdk-* ]]
    return
  fi
  [[ -r $transcript ]] || return 1
  # The first transcript line names the source: "cli", "vscode", "exec" or {"subagent": ...}.
  head -n 1 "$transcript" |
    jq -e '.payload.source | . == "exec" or (type == "object" and has("subagent"))' >/dev/null 2>&1
}

# Who answers approval requests in this Codex turn, for example "user" or "auto_review".
reviewer() {
  [[ -r $transcript ]] || return 0
  jq -Rrn --arg turn "$(field .turn_id)" \
    'last(inputs | fromjson? | select(.type == "turn_context" and .payload.turn_id == $turn)
      | .payload.approvals_reviewer // empty)' "$transcript" 2>/dev/null
}

# Claude Code lists what still runs. An absent list means "unknown", which counts as running.
background() {
  [[ $AGENT == claude ]] || return 1
  ! jq -e '.background_tasks == [] and (.session_crons // []) == []' <<<"$input" >/dev/null 2>&1
}

[[ -n ${AGENT_SOUND_OFF:-} ]] && silent "disabled"
unattended && silent "headless or subagent run"

case $event in
  PreToolUse) play_question "question tool $(field .tool_name)" ;;
  Stop)
    asks && question=yes || question=no
    [[ $question == no ]] && background &&
      silent "background: $(jq -c '[.background_tasks[]? | .type + ":" + (.description // "")[:40]]' <<<"$input")"
    sleep "$SETTLE_SECONDS"
    resumed && silent "work resumed"
    [[ $question == yes ]] && play_question "the answer ends with a question"
    play_done "finished, your turn"
    ;;
  StopFailure)
    [[ -n $(field .agent_id) ]] && silent "subagent error"
    sleep "$SETTLE_SECONDS"
    resumed && silent "work resumed"
    play_question "error $(field .error)"
    ;;
  PermissionRequest)
    who=$(reviewer)
    [[ -n $who && $who != user ]] && silent "approval handled by $who"
    play_question "permission $(field .tool_name)"
    ;;
  Notification)
    just_asked && silent "question already announced"
    play_question "$(field .notification_type)"
    ;;
  *) silent "unhandled event" ;;
esac
