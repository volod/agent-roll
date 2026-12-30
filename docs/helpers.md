# Lean helpers from others

Candidates for the same goals, found by a search on 2026-12-30. All had an active, not archived GitHub
repository on that day. Only gstack and ShellCheck are in use here. **The others were not tried:** read
the code and the license before you install one, and add it only for a problem that you have.

| Goal | Helper | Notes |
| --- | --- | --- |
| Harness | [worktrunk](https://github.com/max-sixty/worktrunk) | Git worktrees for agents that work in parallel |
| Harness | [claude-squad](https://github.com/smtg-ai/claude-squad) | Several agent sessions in one terminal; AGPL |
| Harness | [claude-code-tools](https://github.com/pchalasani/claude-code-tools) | Small tools for Claude Code and Codex |
| Harness | [ccstatusline](https://github.com/sirmalloc/ccstatusline) | Status line for Claude Code |
| Harness | [tdd-guard](https://github.com/nizos/tdd-guard) | Hooks that enforce tests first |
| Harness | [mini-swe-agent](https://github.com/SWE-agent/mini-swe-agent) | A very small agent, good for reading how a harness works |
| Scaffold | [agents.md](https://github.com/agentsmd/agents.md) | The `AGENTS.md` format |
| Scaffold | [skills](https://github.com/anthropics/skills) | Example skills from Anthropic |
| Scaffold | [rulesync](https://github.com/dyoshikawa/rulesync) | One rule source for many agents; the thin adapters here do this without a tool |
| Context | [ast-grep](https://github.com/ast-grep/ast-grep) | Search code by structure, so that an agent reads less |
| Rollout | [ccusage](https://github.com/ccusage/ccusage) | Token use and cost from local transcripts |
| Rollout | [claude-code-transcripts](https://github.com/simonw/claude-code-transcripts) | Transcripts as HTML; last change in February 2026 |
| Rollout | [harbor](https://github.com/harbor-framework/harbor) | Run and evaluate agents on tasks |
| Checks | [ShellCheck](https://github.com/koalaman/shellcheck) | Used by `make ci` |

Worth trying first: `ccusage`, because it only reads local files, and `worktrunk` if you often run two
agents on one repository.
