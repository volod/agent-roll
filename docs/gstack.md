# Install gstack

[gstack](https://github.com/garrytan/gstack) is a set of skills for planning, review and shipping. The
`agent-py` project start guide uses three of them for its interviews. It is optional: that guide also
has the prompts without gstack.

It needs Git and [Bun](https://bun.sh/). Its README asks for Bun 1.4.2 or newer, and setup refuses
versions before 1.3.3.

```bash
# Claude Code
git clone --branch stable --single-branch --depth 1 https://github.com/garrytan/gstack.git \
  ~/.claude/skills/gstack
cd ~/.claude/skills/gstack && GSTACK_UPDATE_CHANNEL=stable ./setup

# Codex
git clone --branch stable --single-branch --depth 1 https://github.com/garrytan/gstack.git ~/gstack
cd ~/gstack && GSTACK_UPDATE_CHANNEL=stable ./setup --host codex
```

Read `setup` before you run it, or ask your agent to. For Claude Code it also adds two hooks to
`~/.claude/settings.json`: a check of destructive commands and one that closes its session log.
`--no-destructive-guard` and `--no-timeline-stop-hook` leave them out. The sound hooks work beside them.

## Keep it small

Setup installs only the core pack. Each further skill costs context in every session, so add single
skills when you need them. These commands are for the Claude Code installation:

```bash
~/.claude/skills/gstack/setup --add-include retro               # add one skill
~/.claude/skills/gstack/bin/gstack-config set telemetry off     # send no usage data
~/.claude/skills/gstack/setup --status                          # check the installation
```

| Use | Claude Code | Codex |
| --- | --- | --- |
| Question an idea before a specification | `/office-hours` | `$office-hours` |
| Check the scope | `/plan-ceo-review` | `$plan-ceo-review` |
| Check the architecture and tests of a plan | `/plan-eng-review` | `$plan-eng-review` |
| Review a change | `/review` | `$review` |
| Update gstack | `/gstack-upgrade` | `$gstack-upgrade` |

The rules in `AGENTS.md` still apply. In particular, `/gstack-ship` commits and pushes, so start it only
when you want that. More: the
[install details](https://github.com/garrytan/gstack/blob/main/docs/install.md).
