# Where to add things

Use this as the map for changes. Keep one concern per file.

## Add a user feature

1. Create `personal/home/features/<area>/<name>.nix`.
2. Import it from a flavor in `personal/home/flavors/` or directly from a profile in `personal/home/profiles/`.
3. Add packages in the feature, not in a flavor.

## Add a system feature

1. Create `devices/nixos/features/<area>/<name>.nix`.
2. Import it from a flavor in `devices/nixos/flavors/` or from a host in `devices/hosts/<hostname>/configuration.nix`.
3. If the feature keeps state (`/var/lib/<service>`, `/etc/<service>`, …), persist it in `devices/nixos/features/system/impermanence-btrfs.nix` — the boot rollback wipes everything else.

## Add a flavor

- Home Manager: `personal/home/flavors/<name>/default.nix`
- NixOS: `devices/nixos/flavors/<name>/default.nix`

A flavor only imports features. It should not contain long option blocks.

## Add a host

1. Add identity to `personal/hosts.nix`.
2. Add hardware, users, and passwords to `devices/hosts.nix`.
3. Create `devices/hosts/<hostname>/configuration.nix` and import flavors/features.
4. For a live ISO, add a host entry with `configuration = ./hosts/<hostname>/configuration.nix`.

## Add a package

1. Add the recipe under `personal/pkgs/<name>/`.
2. Expose it in `personal/overlays/pkgs.nix`.
3. Use it from a feature with `pkgs.<name>`.

## Add a theme

1. Add the scheme file to `personal/themes/`.
2. Set `stylix.base16Scheme` in the profile or flavor.

## Add secrets

Keep real hashes as agenix secrets in `devices/secrets/` (`password-<user>.age`, `password-root.age`), encrypted to the host SSH pubkey in `devices/ssh/`; the private key stays outside the repo. The VM-only throwaway hash stays in `devices/hosts.nix`.

## Verify

```bash
nix flake check
bash devices/tests/impermanence-rollback.sh
```
