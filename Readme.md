# Dotfiles

Monorepo with two flakes behind a root facade (prefer the root flake):

- `personal/` — home-manager, overlays, and `config/`
- `devices/` — NixOS modules and host hardware
- `flake.nix` — re-exports both (`homeConfigurations`, `nixosConfigurations`, `checks`, …)

```bash
# From repo root
home-manager switch --flake .#malbertzard@private-daedalus-host
sudo nixos-rebuild switch --flake .#private-daedalus-host
nix flake check
```

## Setups

Names follow `who-name-where`: whose setup, a Greek figure fitting the machine's role, and where it runs.

| Name | What it is |
|------|------------|
| `private-daedalus-host` | KDE on the real Framework laptop |
| `framework-daedalus-live` | Live ISO of that KDE session |
| `private-daedalus-vm` | GUI QEMU guest of the new session |
| `test-momus-vm` | Minimal headless QEMU guest |

The live ISOs and VMs use the throwaway password **`disko`**. Real host passwords stay outside the repo.

## Lock updates

Prefer updating from the **repo root** so the facade lock stays authoritative:

```bash
nix flake update                 # all inputs
nix flake update personal        # refresh personal + propagate into root lock
nix flake update devices
```

Working inside a child (`cd personal` / `cd devices`) is fine for isolated builds; after changing a child lock, run `nix flake update <child>` from the root so the facade picks it up.

## Adding a host

1. Add an entry to [`personal/hosts.nix`](personal/hosts.nix) (`hostname`, `profile`, `arch`, `user`).
2. Pick one of the two profiles — `private-daedalus` or `minimal` — from `personal/home/profiles/`; all accounts on the host use it.
3. Extend the host in [`devices/hosts.nix`](devices/hosts.nix) (`users`, root password file, `hardware`) and add `devices/hosts/<hostname>/configuration.nix` that imports flavors/features.
4. Outputs/`checks` come from the inventory — no flake wiring.

Host / flavor / feature:

- **Host** — identity, hardware, flavor list
- **Flavor** — curated feature bundles (`*/flavors/*`)
- **Feature** — single concern (`*/features/*`)

## NixOS

```bash
sudo nixos-rebuild switch --flake .#private-daedalus-host
```

Normal-user and root password hashes are agenix secrets in `devices/secrets/` (`password-<user>.age`, `password-root.age`), encrypted to the host SSH public key in `devices/ssh/` and decrypted at activation with `/etc/ssh/ssh_host_ed25519_key` (persisted via impermanence). The private host key never enters the repo. Each NixOS host in [`devices/hosts.nix`](devices/hosts.nix) sets accounts, `extraGroups`, and `uid`. The throwaway VM hash stays in `devices/hosts.nix`.

To change a password, generate a fresh hash and re-encrypt it:

```bash
mkpasswd -m sha-512 | age -R <(ssh-to-age -i devices/ssh/ssh_host_ed25519_key.pub) \
  -o devices/secrets/password-malbertzard.age
```

### VMs

```bash
nix run -L '.#nixosConfigurations.private-daedalus-vm.config.system.build.vm'
nix run -L '.#nixosConfigurations.test-momus-vm.config.system.build.vm'
```

## Home Manager

```bash
home-manager switch --flake .#malbertzard@private-daedalus-host
```

## Layout

```
personal/   personal flake (HM + config/ + themes/)
devices/    devices flake (NixOS)
docs/       operations and contribution notes
flake.nix   thin facade
AGENTS.md   agent entry for this repo

See [docs/adding-things.md](docs/adding-things.md) for where to add features, flavors, hosts, packages, and themes.
```

Agent kit (constitution, rules, modes): [`personal/config/agents/`](personal/config/agents/) → `~/.agents/` via Home Manager.

Home Manager profiles, named `<who>-<greek-name>` (`private-daedalus`, `minimal`), are exported as `legacyPackages.x86_64-linux.homeManagerModules.<name>` and can be imported by another flake. See [docs/OPERATIONS.md](docs/OPERATIONS.md).

To set up Nix for your user on a new machine, run [`scripts/setup-nix.sh`](scripts/setup-nix.sh). It installs Nix, enables flakes and applies `malbertzard@private-daedalus-host`.

For passwords, rebuilds, the KDE session and the VMs, see [docs/OPERATIONS.md](docs/OPERATIONS.md).
