# AGENTS.md project rules

This repository holds agent setup that several projects share. It is the canonical instruction source
for every coding agent that works here.

- **Requests:** before you act on a prompt, check its goal, claims, gaps and consequences, and do not
  agree before you checked. Ask only when a wrong guess is expensive. Otherwise act, and state what you
  assumed. Read the full rule in [Understand the request](scaffold/AGENTS.md#understand-the-request). It is
  kept only there, because other repositories get it from the scaffold.
- **Git:** Do not commit, push or rewrite history unless explicitly asked.
- **Belongs here:** a helper, rule or guide that more than one repository uses. A language-specific
  file belongs in the template of that language, such as agent-py.
- **One owner per file:** `agent-py` owns the owner helpers (`scripts/human/`, `make/human.mk`).
  `scaffold/apply.sh` fetches them for other repositories. `scripts/human/` here is a copy without the
  helpers that need a plan (`agent`) or would bring them back (`helpers-sync`). Fix a shared fault in
  `agent-py` too. Agents do not run these helpers.
- **Lean:** prefer a short Bash script over a dependency, and a link over a copied document.
- **User settings:** a script that changes `~/.claude` or `~/.codex` keeps foreign settings, makes a
  backup and is safe to run twice. Hook trust in Codex is granted by the user, never by an agent.
- **Paths:** no machine-specific absolute paths. Honor `CLAUDE_CONFIG_DIR` and `CODEX_HOME`.
- **Privacy:** transcripts and logs are private. Never commit them or put them in an example.
- **Checks:** run `make ci` before you finish. Add a case to `tests/sound.sh` when the hook changes.
- Use ASCII. When you need a decision, end the message with the question.
