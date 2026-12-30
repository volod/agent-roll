# agent-roll

> Ignorant Agent common sense
>
>> Absolute technological superiority does not save from strategic overconfidence.


Shared setup for coding agents (Claude Code, Codex and Cursor) in [these repositories](https://github.com/volod?tab=repositories).
It follows an agent run from start to finish: what the agent works in, what it saw and what it did.

| Part | Question | Here |
| --- | --- | --- |
| **Harness** | What runs around the agent? | [Sound notifications](docs/agent-sound-notification.md), [gstack](docs/gstack.md), `make doctor` |
| **Scaffold** | What does a repository need first? | [Agent setup](docs/agent-setup.md), shared [AGENTS.md](scaffold/AGENTS.md), owner helpers |
| **Context** | What does the agent see? | [Context practices](context/README.md) |
| **Rollout** | What did the agent do? | `make rollout` summarizes a local transcript |

## Start

You need Bash, Git, Make and `jq`; the sounds also need PipeWire. Everything is tested on Linux only.

```bash
git clone https://github.com/volod/agent-roll.git
cd agent-roll
make doctor            # what is set up on this computer
make sound-install     # hear when an agent asks or finishes
make sound-check
```

In Codex, then run `/hooks` and trust the `notify-sound.sh` entries. Until then Codex stays silent.

## Commands

| Command | Effect |
| --- | --- |
| `make doctor` | Show the agents, helpers and sound hooks of this computer |
| `make sound-install` | Install or update the sound hooks (`A=claude` or `A=codex` for one) |
| `make sound-check` | Play both sounds through the installed hooks |
| `make sound-remove` | Remove the sound hooks |
| `make scaffold TARGET=<repo>` | Add the shared agent files to a repository; existing files stay |
| `make rollout` | Show what was asked, which tools ran and how the newest run ended (`A=codex`, `F=<file>`) |
| `make ci` | Check the scripts and the sound hook |

Owner helpers for work on this repository. You run them, an agent does not. `gitnew` and `gitct` ask
before they change anything.

| Command | Effect |
| --- | --- |
| `make gitnew <slug>` | Update the default branch, delete merged branches and start the next branch, such as `ar-2-<slug>` |
| `make review` | Map what changed on the branch |
| `make trace <term>` | Show where a term appears and its commits |
| `make ask "<question>"` | Ask a read-only agent session that cites its evidence (`A=codex`) |
| `make gitct "<task>"` | Commit everything as `AR-01 \| implemented <task>`, push and print the pull request link |

## Where things belong

- **Here:** what several repositories share and is not tied to a language.
- **In the language template:** package layout, checks and planning tools. The templates are
[agent-py](https://github.com/volod/agent-py), [agent-go](https://github.com/volod/agent-go),
[agent-rs](https://github.com/volod/agent-rs), [agent-cpp](https://github.com/volod/agent-cpp) and
[agent-lean](https://github.com/volod/agent-lean).
- **In** `agent-py`**:** the owner helpers (`make gitnew`, `make gitct` and others). `make scaffold` fetches
them from there. This repository keeps a copy of those that work without a plan.

Transcripts can hold private data. `make rollout` only prints to the terminal. It does not judge a run:
neither agent records a score, so look at the checks of the repository for that.

[Lean helpers from others](docs/helpers.md) lists tools worth a look. Rules for changes are in
[AGENTS.md](AGENTS.md). MIT, see [LICENSE](LICENSE).
