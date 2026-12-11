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
      . ${./rollback-parser.sh}
      if [[ -e /btrfs_tmp/@root ]]; then
        mkdir -p /btrfs_tmp/old_roots
        timestamp=$(date --date="@$(stat -c %Y /btrfs_tmp/@root)" "+%Y-%m-%d_%H:%M:%S")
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
      "/etc/ssh"
    ];
    files = [
      "/etc/machine-id"
    ];
  };
}
