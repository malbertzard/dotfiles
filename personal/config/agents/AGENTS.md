# AGENTS.md

Personal agent entry point for Mathis. Installed at `~/.agents/AGENTS.md` so
Cursor, Claude Code, Codex, OpenCode, and Emacs agent-shell share one kit.

## Read order

1. [CONSTITUTION.md](CONSTITUTION.md) — principles and hard limits  
2. [RULES.md](RULES.md) — day-to-day operating rules  
3. Active mode — [plan](modes/plan.md) or [implement](modes/implement.md)  
4. Nearest project `AGENTS.md` (overrides personal defaults for that repo)

## Modes (only two)

| Mode | When | File |
|------|------|------|
| **plan** | Design, review, or ambiguous work — no edits | [modes/plan.md](modes/plan.md) |
| **implement** | User asked for a change — make the diff | [modes/implement.md](modes/implement.md) |

If the user does not name a mode: use **plan** for questions / design; use
**implement** when they ask you to build, fix, or change something.

## Machine defaults

- Dotfiles monorepo: `~/code/proj/dotfiles` (see that repo's root `AGENTS.md`)
- Agent skills: `~/.agents/skills` (and `~/.claude/skills`) — emacs-skills plus
  personal skills from `config/agents/skills/` (e.g. `locus`)
- Prefer `emacsclient` over `emacs` when the Emacs server is up

## Token hygiene

Prefer region/error context, `lean-ctx`, Locus (`locus_*` when MCP is up), and
emacs-skills (`/open`, `/dired`, `/describe`, …) over dumping whole trees into
prompts.
