# Dotfiles

Monorepo with two flakes behind a root facade (prefer the root flake):

- `personal/` — home-manager, overlays, and `config/`
- `devices/` — NixOS modules and host hardware
- `flake.nix` — re-exports both (`homeConfigurations`, `nixosConfigurations`, `checks`, …)

```bash
# From repo root
home-manager switch --flake .#malbertzard@work-metis-host
sudo nixos-rebuild switch --flake .#private-prometheus-host
nix flake check
```

## Setups

Names follow `who-name-where`: whose setup, a Greek figure fitting the machine's role, and where it runs.

| Name | What it is |
|------|------------|
| `private-orpheus-host` | x86_64 Linux, user-space Nix, full private desktop + development tools (Home Manager only) |
| `private-chaos-host` | aarch64 Linux, portable language toolchain (Home Manager only) |
| `private-hyperion-host` | Apple Silicon macOS, portable language toolchain (Home Manager only) |
| `work-athena-host` | x86_64 Linux work desktop (Home Manager only) |
| `work-metis-host` | x86_64 Linux work account, CLI and git only (Home Manager only) |
| `private-prometheus-host` | Framework laptop, NixOS with Hyprland, real machine |
| `test-sisyphus-vm` | Throwaway Hyprland GUI VM, no persistence |
| `test-tantalus-disko` | Headless disko + dual LUKS + impermanence VM, persistent qcow |
| `test-ixion-disko` | Hyprland GUI on disko + dual LUKS + impermanence, persistent qcow |
| `framework-hermes-live` | Throwaway live ISO of the Framework stack, auto-login to Hyprland, no disk install |

Both disko test VMs use the throwaway LUKS passphrase **`disko`** for `cryptsystem` and `crypthome`. Real host passwords stay outside the repo.

## Lock updates

Prefer updating from the **repo root** so the facade lock stays authoritative:

```bash
nix flake update                 # all inputs
nix flake update personal        # refresh personal + propagate into root lock
nix flake update devices
```

Working inside a child (`cd personal` / `cd devices`) is fine for isolated builds; after changing a child lock, run `nix flake update <child>` from the root so the facade picks it up.

## Adding a host

**Home Manager only** (`work-metis-host`, `work-athena-host`, …):

1. Add an entry to [`personal/hosts.nix`](personal/hosts.nix) (`hostname`, `dir`, `arch`, `user`).
2. Either give the host `accounts` with a `profile` from `personal/home/profiles/`, or add `personal/hosts/<dir>/home.nix` that imports `home/base.nix` plus flavors (and any host-only extras). Profiles replace the flavor list; host files keep their extras.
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
sudo nixos-rebuild switch --flake .#private-prometheus-host
```

Normal-user and root password hashes live in a local flake input at `../dotfiles-secrets/secrets.nix` (template: [`personal/secrets.example.nix`](personal/secrets.example.nix)), outside this repo. [`personal/users.nix`](personal/users.nix) reads them. Each NixOS host in [`devices/hosts.nix`](devices/hosts.nix) imports the accounts into a `users` list and sets `extraGroups` / `uid` per device. The throwaway VM hash stays in `devices/hosts.nix`.

```bash
mkpasswd -m sha-512   # paste into ../dotfiles-secrets/secrets.nix
```

### VM smoke test

```bash
cd devices
nix build -L .#nixosConfigurations.private-prometheus-host.config.system.build.vm
./result/bin/run-nixos-vm
```

## Home Manager

```bash
home-manager switch --flake .#malbertzard@work-metis-host
```

## Layout

```
personal/   personal flake (HM + config/)
devices/    devices flake (NixOS)
flake.nix   thin facade
AGENTS.md   agent entry for this repo
```

Agent kit (constitution, rules, modes): [`personal/config/agents/`](personal/config/agents/) → `~/.agents/` via Home Manager.

Home Manager profiles, named `<who>-<greek-name>` (for example `private-prometheus`, `work-athena`), are exported as `legacyPackages.x86_64-linux.homeManagerModules.<name>` and can be imported by another flake. See [OPERATIONS.md](OPERATIONS.md).

To set up Nix for your user on a new machine, run [`scripts/setup-nix.sh`](scripts/setup-nix.sh). It installs Nix, enables flakes and applies the current user's portable `<user>@private-orpheus-host` (or `private-chaos-host` / `private-hyperion-host`) Home Manager config.

For passwords, rebuilds, the Hyprland session, the VM and impermanence, see [OPERATIONS.md](OPERATIONS.md).
