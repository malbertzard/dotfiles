{ ... }:
{
  # Ephemeral root (tmpfs). State lives under /persist and /home (btrfs).
  fileSystems."/persist".neededForBoot = true;
  fileSystems."/nix".neededForBoot = true;

  boot.initrd.systemd.enable = true;

  environment.persistence."/persist" = {
    hideMounts = true;
    directories = [
      "/var/lib/nixos"
      "/var/lib/systemd"
      "/var/lib/NetworkManager"
      "/var/lib/bluetooth"
      "/var/lib/fprint"
      "/var/lib/fwupd"
      "/var/lib/power-profiles-daemon"
      "/var/lib/libvirt"
      "/var/lib/docker"
      "/var/cache/libvirt"
      "/etc/NetworkManager/system-connections"
      "/etc/ssh"
      "/root"
    ];
    files = [
      "/etc/machine-id"
      "/etc/adjtime"
    ];
  };

  # Declarative users: passwords live on the persistent volume.
  # Create once after install:
  #   sudo mkdir -p /persist/passwords
  #   mkpasswd -m sha-512 | sudo tee /persist/passwords/$USER
  users.mutableUsers = false;
}
