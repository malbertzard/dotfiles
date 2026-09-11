{ lib, pkgs, ... }:
let
  # Same bootstrap hash as devices/secrets (password: changeme). Override only
  # inside the QEMU vmVariant so smoke boots do not need the host private key.
  testHash = "$6$g74RYSmLFIm5kP8Y$xGjdWHhS2QTO1b5BF6HPPAE.cXEhAW49wBWfjXtOcr4omsEHPuy6buOZWGdykycwUEpBWE5GGLkQ7w9Mk83.y0";
in
{
  virtualisation.vmVariant = {
    virtualisation.useDefaultFilesystems = true;
    virtualisation.memorySize = 2048;
    virtualisation.diskSize = 4096;

    # Drop host mounts; qemu-vm provides /.
    fileSystems = lib.mkForce { };
    swapDevices = lib.mkForce [ ];

    boot.kernelPackages = lib.mkForce pkgs.linuxPackages;
    boot.extraModulePackages = lib.mkForce [ ];
    boot.initrd.kernelModules = lib.mkForce [ ];
    boot.initrd.systemd.enable = lib.mkForce false;

    # Skip graphical DisplayLink / SDDM for a headless multi-user smoke test.
    services.displayManager.sddm.enable = lib.mkForce false;
    services.desktopManager.plasma6.enable = lib.mkForce false;
    systemd.services.displaylink-server.enable = lib.mkForce false;

    # Bypass agenix identity chicken-egg in the throwaway VM.
    age.secrets = lib.mkForce { };
    age.identityPaths = lib.mkForce [ ];
    users.users.malbertzard.hashedPasswordFile = lib.mkForce null;
    users.users.root.hashedPasswordFile = lib.mkForce null;
    users.users.malbertzard.hashedPassword = lib.mkForce testHash;
    users.users.root.hashedPassword = lib.mkForce testHash;
  };
}
