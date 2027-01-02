# Set up a computer and a repository for agents

## A new computer

1. Install Git, `jq`, Node.js and [uv](https://docs.astral.sh/uv/).
2. Install the agents and sign in to each once:
   - Claude Code: follow the [setup guide](https://code.claude.com/docs/en/setup), then run `claude`.
   - Codex: `npm install -g @openai/codex`, then run `codex`.
3. Clone `agent-roll`, then run `make doctor` to see what is missing.
4. Run `make sound-install` and follow the [sound guide](agent-sound-notification.md).
5. Optional: [install gstack](gstack.md).

## A new repository

Start from the template of the language. Each one is a GitHub template or skeleton with its own rules
and checks: [agent-py](https://github.com/volod/agent-py), [agent-go](https://github.com/volod/agent-go),
[agent-rs](https://github.com/volod/agent-rs), [agent-cpp](https://github.com/volod/agent-cpp),
[agent-lean](https://github.com/volod/agent-lean).

`agent-py` is the reference for the planning workflow: specification, plan, task records and audits.
Its [project start guide](https://github.com/volod/agent-py/blob/main/docs/guide/project-start.md)
leads from an idea to the first plan.

## An existing repository

```bash
make scaffold TARGET=../my-repo
```

This adds the shared `AGENTS.md`, the thin `CLAUDE.md` and `GEMINI.md`, and the owner helpers from
`agent-py`. It never overwrites a file. If the repository already has an `AGENTS.md`, copy the section
[Understand the request](../scaffold/AGENTS.md#understand-the-request) into it by hand. Then:

1. Replace the placeholders in `AGENTS.md` and delete what does not apply.
2. Include `make/human.mk` in the root `Makefile` before its other targets.
3. Ask each agent in a new session to name the rules, the check command and what it must not do.

`make agent` in the target needs the plan tools of `agent-py`, and `make review` ends with an error
after its report without them. The other helpers need only Git and Bash, and `ask` an agent CLI. Later, `make helpers-sync` in the target fetches newer helpers.

## Owner helpers

You run these, not the agent. A usual cycle is `make gitnew`, `make agent`, `make review`, `make gitct`.

| Command | Effect |
| --- | --- |
| `make gitnew <slug>` | Update the default branch, delete merged branches, start the next numbered branch |
| `make agent` | Start a session on the next plan task (`A=codex`, `L=human`) |
| `make ask "<question>"` | Ask a read-only session that cites its evidence |
| `make trace <term>` | Show where a term appears and its commits |
| `make review` | Map the branch changes for review |
| `make gitct "<task>"` | Commit everything and push, after you confirm |
