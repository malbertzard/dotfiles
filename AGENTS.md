# AGENTS.md

Instructions for coding agents working in this dotfiles monorepo.

Personal standing rules (all agents on this machine): `personal/config/agents/` → installed at `~/.agents/`. Read that kit first for constitution, rules, and modes.

## Layout

| Path | Role |
|------|------|
| `personal/` | Home Manager, overlays, `config/`, `agents/` |
| `devices/` | NixOS modules and host hardware |
| `flake.nix` | Facade re-exporting both flakes |

Prefer the **root** flake for builds and updates.

## Commands

```bash
# From repo root
home-manager switch --flake .#malbertzard@debian
sudo nixos-rebuild switch --flake .#nixos
nix flake check

nix flake update                 # all inputs
nix flake update personal
nix flake update devices
```

Password hashes: `mkpasswd -m sha-512` → `personal/users.nix` (users) or `devices/hosts.nix` (root).

## Conventions

- Feature = single concern under `*/features/*`; flavor = curated bundle; host = identity + hardware.
- Keep agent instructions in `personal/config/agents/` (global) or this file (repo-specific). Do not scatter one-off prompt docs.
- Emacs config source of truth: `personal/config/emacs/.config/emacs/init.org` (tangled by HM).
- Use `emacsclient`, not a separate `emacs` process, when the server is running.

## Modes

Use `~/.agents/modes/plan.md` or `~/.agents/modes/implement.md`. Default: plan for questions, implement when asked to change the repo.
