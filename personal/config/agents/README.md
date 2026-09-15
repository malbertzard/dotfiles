# Agents config

Program config for coding agents (Cursor, Claude Code, Codex, OpenCode, agent-shell, …), same layout idea as `config/emacs`, `config/git`, etc.

Home Manager installs these under `~/.agents/` (and a thin Claude entry at `~/.claude/CLAUDE.md`).

| File | Role |
|------|------|
| [AGENTS.md](AGENTS.md) | Entry point — read first |
| [CONSTITUTION.md](CONSTITUTION.md) | Standing principles and hard limits |
| [RULES.md](RULES.md) | Day-to-day operational rules |
| [modes/](modes/) | Behavior modes (`plan`, `implement`) |
| [skills/](skills/) | Personal Agent Skills (merged with emacs-skills → `~/.agents/skills`) |

Keep this kit small. Prefer updating these files over scattering one-off prompts.
