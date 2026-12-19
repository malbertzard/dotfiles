# Blank @root on cold boot + persist selected paths under /persist.
# Hibernate resume never reaches this unit, so the swap image stays valid.
{ pkgs, ... }:
{
  fileSystems."/persist".neededForBoot = true;
  fileSystems."/home".neededForBoot = true;

  boot.initrd.systemd.services.rollback = {
    description = "Rollback btrfs root subvolume (@root)";
    wantedBy = [ "initrd.target" ];
    after = [
      "systemd-cryptsetup@cryptsystem.service"
      "dev-sysvg-root.device"
    ];
    before = [ "sysroot.mount" ];
    # A failed rollback must stop loudly, not boot silently on the old
    # root with impermanence off (exiting the emergency shell continues
    # the boot if that is really wanted).
    unitConfig.OnFailure = "emergency.target";
    unitConfig.DefaultDependencies = "no";
    serviceConfig.Type = "oneshot";
    path = [
      pkgs.btrfs-progs
      pkgs.util-linux
      pkgs.coreutils
      pkgs.findutils
      pkgs.gawk
    ];
    script = ''
      mkdir -p /btrfs_tmp
      mount /dev/sysvg/root /btrfs_tmp
      # Inline the parser: a store path interpolated here would not be
      # packed into the initrd, so sourcing it fails at boot.
      ${builtins.readFile ./rollback-parser.sh}
      if [[ -e /btrfs_tmp/@root ]]; then
        mkdir -p /btrfs_tmp/old_roots
        timestamp=$(date --date="@$(stat -c %Y /btrfs_tmp/@root)" "+%Y-%m-%d_%H:%M:%S").$(date +%N)
        mv /btrfs_tmp/@root "/btrfs_tmp/old_roots/$timestamp"
      fi

      delete_old_rollback_subvolumes /btrfs_tmp

      btrfs subvolume create /btrfs_tmp/@root
      umount /btrfs_tmp
    '';
  };

  environment.persistence."/persist" = {
    hideMounts = true;
    directories = [
      "/var/log"
      "/var/lib/nixos"
      "/var/lib/systemd/coredump"
      "/var/lib/systemd/random-seed"
      "/var/lib/systemd/timesync"
      "/etc/NetworkManager/system-connections"
      "/var/lib/NetworkManager"
      "/etc/ssh"
      # Login-manager state (would otherwise reset every boot). Docker here
      # is rootless: its data lives in ~/.local/share/docker under /home.
      "/var/lib/sddm"
      "/var/lib/fwupd"
      "/var/lib/power-profiles-daemon"
      # Paired Bluetooth devices, fingerprint enrollments, printer definitions.
      {
        directory = "/var/lib/bluetooth";
        mode = "0700";
      }
      {
        directory = "/var/lib/fprint";
        mode = "0700";
      }
      {
        directory = "/var/lib/cups";
        user = "root";
        group = "lp";
        mode = "0750";
      }
      "/etc/cups"
      # ICC colour profiles managed by colord.
      "/var/lib/colord"
      # Last-session/avatar choices.
      "/var/lib/AccountsService"
    ];
    files = [
      "/etc/machine-id"
    ];
  };
}
