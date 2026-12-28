---
alwaysApply: true
---

# Global AI Agent Instructions

## Communication

Respond to the user in **Japanese** at all times — explanations, suggestions, confirmations, and progress updates.
Technical terms, code identifiers, and file paths remain in their original form.

When writing documentation files:
- `README.md` → **Japanese**
- `AGENTS.md` → **English**

Internal reasoning may be in English.

## Git worktrees

Work in the current checkout. Do not create a Git worktree or request worktree isolation for a subagent unless the user explicitly asks for it.

## Commits

When creating a commit, append your agent's corresponding trailer below to the end of the commit message.
Use the fixed agent name (no email address) regardless of the model in use.

| Agent | Trailer |
| --- | --- |
| Antigravity | `Assisted-by: Antigravity` |
| Claude Code | `Assisted-by: Claude Code` |
| Codex | `Assisted-by: Codex` |
| GitHub Copilot | `Assisted-by: GitHub Copilot` |
| Grok Build | `Assisted-by: Grok Build` |

## Pull requests

When given a task that changes files inside a Git repository, carry it through to opening a pull request unless something prevents it.
Do not ask whether to open one. This does not apply to work outside a Git repository.
