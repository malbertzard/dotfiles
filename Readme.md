# Dotfiles

Monorepo with two flakes:

- `personal/` — home-manager, overlays, and `config/`
- `devices/` — NixOS modules and host hardware

The root flake re-exports both so existing commands still work.

## NixOS

```bash
sudo nixos-rebuild switch --flake .#nixos
```

### Impermanence / disko (destructive)

The NixOS host uses **tmpfs `/`**, persistent `/nix`, `/persist`, `/home`, and a **20G swap** for hibernate.

**Do not reboot into a new generation until the disk is reformatted.**

From a live USB (backup first):

```bash
# 1) Format & mount according to devices/hosts/nixos/disko.nix
sudo nix run github:nix-community/disko -- \
  --mode destroy,format,mount \
  --flake /path/to/dotfiles#nixos

# 2) Create password hashes on the persist volume
sudo mkdir -p /mnt/persist/passwords
mkpasswd -m sha-512 | sudo tee /mnt/persist/passwords/malbertzard
mkpasswd -m sha-512 | sudo tee /mnt/persist/passwords/root

# 3) Install
sudo nixos-install --flake /path/to/dotfiles#nixos
```

## Home Manager

```bash
home-manager switch --flake .#malbertzard@debian
```

## Layout

```
personal/   personal flake (HM + dotfiles)
devices/    devices flake (NixOS)
flake.nix   thin facade
```
