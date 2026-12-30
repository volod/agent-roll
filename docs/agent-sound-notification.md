# Sound notifications for Claude Code and Codex

A sound plays when an agent needs you: it asks a question, wants a permission, finished and waits, or
stopped on an error. It stays silent while background work runs or the agent goes on by itself.

The scripts are in the `agent-roll` repository under `harness/sound/`. Tested with Claude Code
2.1.358, Codex 0.180.0, Ubuntu and PipeWire.

## Install

```bash
sudo apt install jq pipewire-bin sound-theme-freedesktop     # only if something is missing
git clone https://github.com/volod/agent-roll.git
cd agent-roll
make sound-install     # both agents, or A=claude / A=codex
make sound-check       # plays "done", then "question", for each agent
```

The installer copies `notify-sound.sh` to `~/.claude/hooks/` and `~/.codex/hooks/` and merges the hooks
into `~/.claude/settings.json` and `~/.codex/hooks.json`. Other settings stay, a changed file is backed
up beside itself, and a second run changes nothing. Run it again after an update of the repository.

**Codex needs one more step from you.** It skips new and changed hooks until you trust them. Restart
Codex, run `/hooks` and trust the `notify-sound.sh` entries. An agent must not do this for you.
In Claude Code, `/hooks` shows the entries. Restart a session that does not use them yet.

The sound plays on the computer where the agent runs. Over SSH you hear nothing on your own computer.

### Let an agent do it

```text
Read docs/agent-sound-notification.md in the agent-roll repository and set up the sound notifications
on this computer. Ask me before you install packages; I run sudo commands myself. Run make
sound-install and make sound-check and show me the log lines. Do not trust the Codex hooks for me: tell
me to run /hooks. If the echook plugin is installed, show me what you would remove and ask first. Then
ask me whether I heard both sounds. A log line does not prove that a sound was audible.
```

## What plays when

| Moment | Claude Code | Codex |
| --- | --- | --- |
| A question or plan dialog opens | "question", at once | "question", at once (no plan dialog hook) |
| The turn ends with a question in the text | "question" after 4 seconds, also while background work runs | "question" after 4 seconds |
| The turn ends without a question | "done" after 4 seconds | "done" after 4 seconds |
| A permission prompt waits for you | "question" after about 6 seconds without typing | "question", at once |
| The turn dies on an error | "question", except rate limit and overload | silent, Codex has no hook for it |
| Background work or a wakeup is pending | silent | not reported by Codex, so "done" can play |
| Work goes on within the 4 seconds | silent | silent |
| Automatic reviewer decides a permission | no prompt, so silent | silent |
| Headless or subagent run | silent | silent |

"done" is `complete.oga`. "question" is `phone-incoming-call.oga` at 60% volume.

A question counts when the last line of the answer ends with `?`. The rules in `scaffold/AGENTS.md` ask
agents to end with the question for this reason.

## Adjust

Set these in the shell that starts the agent. They work for both agents.

| Variable | Meaning | Default |
| --- | --- | --- |
| `AGENT_SOUND_OFF=1` | No sounds | not set |
| `AGENT_SOUND_DONE` | File for "done" | `complete.oga` |
| `AGENT_SOUND_QUESTION` | File for "question" | `phone-incoming-call.oga` |
| `AGENT_SOUND_VOLUME` | Volume of "question", with `pw-play` | `0.6` |
| `AGENT_SOUND_SETTLE` | Seconds to wait after a turn ends | `4` |
| `AGENT_SOUND_PLAYER` | Player command | `pw-play` |
| `AGENT_SOUND_LOG` | Log file | `notify-sound.log` beside the script |

## If it does not work

`make doctor` shows whether the hooks are installed and the last event. Each decision is a line in
`~/.claude/hooks/notify-sound.log` or `~/.codex/hooks/notify-sound.log`.

- **No new line:** the hook did not run. Check `/hooks` and restart the agent. In Codex the usual cause
  is missing trust. `codex features list` must show `hooks` as `true`.
- **`PLAY` but you hear nothing:** play the file with `pw-play` and check the volume and the output
  device with `wpctl status`. An `ERROR` line means that the player failed.
- **You hear "done" but not "question":** compare the loudness of the files. An earlier version used
  `window-question.oga`, which peaks at -20 dB against -3 dB for `complete.oga`. Measure with
  `ffmpeg -i FILE -af volumedetect -f null -`.
- **`silent: background: []` after every answer:** this Claude Code version does not report background
  tasks. Update it.
- **Without PipeWire:** set `AGENT_SOUND_PLAYER=paplay`. The installer still asks for `pw-play`; remove
  it from the check there. macOS is not supported: its `date` lacks the options that the script uses.

`make sound-remove` removes the hooks, the script and its log. The backups stay.

## Replace the echook plugin

The plugin `audio-hooks@chanmeng-audio-hooks` plays its own sounds too. `claude plugin list` shows it.
Remove its entries (`audio-hooks` in the command) from `~/.codex/hooks.json` first, because they can run
code from the plugin folder. Then run:

```bash
claude plugin uninstall audio-hooks@chanmeng-audio-hooks
claude plugin marketplace remove chanmeng-audio-hooks
```
