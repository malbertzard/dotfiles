# Dotfiles

Monorepo with two flakes behind a root facade (prefer the root flake):

- `personal/` — home-manager, overlays, and `config/`
- `devices/` — NixOS modules and host hardware
- `flake.nix` — re-exports both (`homeConfigurations`, `nixosConfigurations`, `checks`, …)

```bash
# From repo root
home-manager switch --flake .#malbertzard@debian
sudo nixos-rebuild switch --flake .#nixos
nix flake check
```

## Lock updates

Prefer updating from the **repo root** so the facade lock stays authoritative:

```bash
nix flake update                 # all inputs
nix flake update personal        # refresh personal + propagate into root lock
nix flake update devices
```

Working inside a child (`cd personal` / `cd devices`) is fine for isolated builds; after changing a child lock, run `nix flake update <child>` from the root so the facade picks it up.

## Adding a host

**Home Manager only** (`debian`, `pop-os`, …):

1. Add an entry to [`personal/hosts.nix`](personal/hosts.nix) (`hostname`, `dir`, `arch`, `user`).
2. Add `personal/hosts/<dir>/home.nix` that imports `home/base.nix` plus flavors.
3. Outputs/`checks` are generated from the inventory — no flake wiring.

**NixOS:**

1. Ensure the host exists in `personal/hosts.nix`.
2. Extend it in [`devices/hosts.nix`](devices/hosts.nix) (`users` list, `rootHashedPassword`, `hardware`, …).
3. Add `devices/hosts/<dir>/configuration.nix` (+ hardware as needed) that imports flavors/features.
4. `nixosConfigurations` and `checks` come from the inventory.

Host / flavor / feature:

- **Host** — identity, disk/hardware, flavor list
- **Flavor** — curated feature bundles (`*/flavors/*`)
- **Feature** — single concern (`*/features/*`)

## NixOS

```bash
sudo nixos-rebuild switch --flake .#nixos
```

Normal-user password hashes live in [`personal/users.nix`](personal/users.nix) (`accounts.<name>.hashedPassword`). Each NixOS host in [`devices/hosts.nix`](devices/hosts.nix) imports one or more of those accounts into a `users` list and sets `extraGroups` / `uid` per device. Root’s hash stays on the device (`rootHashedPassword`).

```bash
mkpasswd -m sha-512   # paste into personal/users.nix (users) or devices/hosts.nix (root)
```

### VM smoke test

```bash
cd devices
nix build -L .#nixosConfigurations.nixos.config.system.build.vm
./result/bin/run-nixos-vm
```

## Home Manager

```bash
home-manager switch --flake .#malbertzard@debian
```

## Layout

```
personal/   personal flake (HM + config/)
devices/    devices flake (NixOS)
flake.nix   thin facade
AGENTS.md   agent entry for this repo
```

Agent kit (constitution, rules, modes): [`personal/config/agents/`](personal/config/agents/) → `~/.agents/` via Home Manager.
