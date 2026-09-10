# Dotfiles

Monorepo with two flakes:

- `personal/` — home-manager, overlays, and `config/`
- `devices/` — NixOS modules and host hardware

The root flake re-exports both so existing commands still work.

## NixOS

```bash
sudo nixos-rebuild switch --flake .#nixos
# or directly:
# sudo nixos-rebuild switch --flake ./devices#nixos
```

## Home Manager

```bash
home-manager switch --flake .#malbertzard@debian
# or:
# home-manager switch --flake ./personal#malbertzard@debian
```

## Layout

```
personal/   personal flake (HM + dotfiles)
devices/    devices flake (NixOS)
flake.nix   thin facade
```
