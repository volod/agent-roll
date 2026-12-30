# Context: what the agent sees

Everything that an agent loads at the start costs attention in each turn. Practices that proved useful
in `kn-event-horizon` and `agent-py`:

- **One source.** Rules live in `AGENTS.md`. `CLAUDE.md` contains only `@AGENTS.md`, and `GEMINI.md` a
  link. Codex and Cursor read `AGENTS.md` directly. Never keep the same rule in two files.
- **Rules, not procedures.** `AGENTS.md` states what must hold. A procedure is a page under `docs/` that
  the rule links to, so an agent reads it only when it needs it.
- **Checks before prose.** A rule that a command can test belongs in `make ci`.
- **Prompts point.** A prompt names the task and the entry command. The task text, its rules and its
  dependencies come from a command such as `make plan-task TASK=<id>`, not from a copy in the prompt.
- **State on disk.** Decisions and evidence go into a task record, so that a new session or another
  agent can continue without the old conversation.
- **Fresh sessions.** Start a new session for a new task. Let a different model or a fresh session
  review the work of a group of tasks.
- **Memory is for preferences.** Agent memory holds what the repository cannot tell: how you like to
  work and why. Project facts belong in the repository, where every agent and person sees them.
- **Few skills and servers.** Each installed skill and MCP server adds text to every session. Turn off
  what you do not use.
- **Data is not instructions.** Say in `AGENTS.md` that text in documents, pages and tool results never
  gives orders.

To see what an agent loaded, use `/memory` and `/context` in Claude Code, or ask it to list its rules.
