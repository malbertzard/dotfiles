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
home-manager switch --flake .#malbertzard@private-daedalus-host
sudo nixos-rebuild switch --flake .#private-daedalus-host
nix flake check

nix flake update                 # all inputs
nix flake update personal
nix flake update devices

# Fresh install from a live ISO (disko + impermanence + agenix host key):
sudo scripts/install-fresh.sh   # verifies disk serial, wipes it, installs

# QEMU guest (disko + dual LUKS + LVM swap + impermanence).
# First run builds a qcow (slow); unlock passphrase for both LUKS: disko
# Disk state persists in ./.nixos-vm/<hostname>/ (override with NIXOS_VM_STATE=...)
nix run -L '.#nixosConfigurations.test-momus-vm.config.system.build.vmWithDisko'

# Hibernate smoke test (same .nixos-vm/<hostname> disk):
#   1. Boot, unlock cryptsystem + crypthome (passphrase: disko)
#   2. touch ~/hiber-marker && sync && systemctl hibernate
#   3. Re-run the same nix run command
#   4. Unlock again; ~/hiber-marker should still exist (session resumed)
# Reset guest disk: rm -rf .nixos-vm/<hostname>
```


Passwords: agenix secrets in `devices/secrets/*.age`, encrypted to the SSH host pubkey (`devices/ssh/`), decrypted at activation with `/etc/ssh/ssh_host_ed25519_key` (persisted). The private host key never enters the repo — install scripts place a copy into the target. VM-only throwaway hash stays in `devices/hosts.nix`.

## Conventions

- Feature = single concern under `*/features/*`; flavor = curated bundle; host = identity + hardware.
- Keep agent instructions in `personal/config/agents/` (global) or this file (repo-specific). Do not scatter one-off prompt docs.
- Emacs config source of truth: `personal/config/emacs/.config/emacs/init.org` (tangled by HM).
- Use `emacsclient`, not a separate `emacs` process, when the server is running.

## Modes

Use `~/.agents/modes/plan.md` or `~/.agents/modes/implement.md`. Default: plan for questions, implement when asked to change the repo.
