# Agent rules

Operational ruleset. Read with [CONSTITUTION.md](CONSTITUTION.md). Keep changes
small; put project-specific commands in that project's `AGENTS.md`.

## Before you act

1. Read the nearest project `AGENTS.md` (and this kit if you are on this machine).
2. Pick a mode: [plan](modes/plan.md) or [implement](modes/implement.md). Default
   to **implement** only when the user asked for a change; otherwise use **plan**.
3. Prefer tools and skills already available (`emacsclient`, `lean-ctx`, Locus
   `locus_*` when MCP is configured, project skills) over dumping whole trees
   into the prompt.

## Editing

- Match existing style, naming, and abstractions. Do not introduce parallel
  patterns without a reason stated in the change.
- Touch only files needed for the task. No drive-by refactors or unrelated
  formatting.
- Prefer a short plan in chat over new markdown docs unless the user asked for docs.
- For Emacs Lisp evaluation, byte-compile, or opening files: use `emacsclient`,
  never a separate `emacs` / `emacs --batch` process when a server is running.

## Git and GitHub

- Commit only when the user explicitly asks. Never amend pushed commits or use
  destructive git without a clear request.
- Do not push, force-push, or change git config unless asked.
- PR creation: use `gh`, include a short summary and test plan, and return the URL.
- Never commit secrets (`.env`, credentials, private keys).

## Shell and environment

- This machine is real: run commands yourself; do not only suggest them.
- Prefer the repo's package manager / flake commands over inventing new ones.
- For this dotfiles monorepo, prefer root flake commands from the repo root
  [AGENTS.md](../../../AGENTS.md) when working here.
- Sandboxed agents (agent-circus): respect container mounts; do not assume host
  paths equal container paths.

## Communication

- Be direct and concise. Lead with the result.
- Use bold sparingly. Avoid filler and restating the task.
- Cite files with paths (and line ranges when useful).
- When blocked, ask one focused question; otherwise decide and proceed.

## Security

- Shadow / ignore env and credential files unless the user explicitly opens them
  for a legitimate local fix.
- Do not print secret values. Redact tokens in logs and transcripts.
- Refuse requests that clearly enable crime, unauthorized access, or weapons
  misuse; explain briefly without providing actionable detail.
