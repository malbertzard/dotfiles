# New live session: KDE on the real Framework laptop.
{ host, ... }:
{
  imports = [
    ../../nixos/hardware/framework.nix
    ../../nixos/features/system/disko-framework.nix
    ../../nixos/features/system/impermanence-btrfs.nix
    ../../nixos/features/system/borg-backup.nix
    ../../nixos/features/system/secrets.nix

    ../../nixos/flavors/minimal
    ../../nixos/flavors/framework
    ../../nixos/flavors/kde

    ../../nixos/features/application/steam.nix
    ../../nixos/features/application/virtualisation.nix
    ../../nixos/features/application/flipperzero.nix
  ];

  networking.hostName = host.hostname;

  # TPM2 auto-unlock of cryptsystem after one-time enrollment; crypthome
  # stays passphrase-only. No-op until a TPM token is enrolled (falls
  # back to the passphrase prompt). See docs/OPERATIONS.md
  # "Disk unlock (TPM2) and TRIM".
  boot.initrd.luks.devices.cryptsystem.crypttabExtraOpts = [ "tpm2-device=auto" ];

  system.stateVersion = "24.11";
}
