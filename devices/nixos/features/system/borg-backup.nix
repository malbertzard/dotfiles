# One-off migration access to the pre-migration borg repo — NOT a recurring
# backup. The repo (archive pre-migration-2026-12-11, repokey-BLAKE2b) lives
# in a loop-mounted ext4 image on the external NTFS drive; after cherry-picking
# files during the migration it can be deleted and these mounts removed.
# See docs/OPERATIONS.md "Borg backup" and docs/MIGRATION.md.
{ pkgs, ... }:
{
  # Stable system mount of the external drive (takes over from udisks
  # automount so the loop image is available at boot, drive permitting).
  fileSystems."/run/media/malbertzard/Externe" = {
    device = "/dev/disk/by-uuid/A20E3EE80E3EB55F";
    fsType = "ntfs3";
    options = [
      "nofail"
      "uid=1000"
      "gid=100"
    ];
  };

  # Deliberately read-write: `borg mount` must create repo lock files and
  # fails on a read-only filesystem (verified). Keep usage read-only by
  # hand instead: borg mount/extract/list only, no delete/prune/compact,
  # and `sync` before unplugging the drive.
  fileSystems."/mnt/borg-store" = {
    device = "/run/media/malbertzard/Externe/borg-store.img";
    fsType = "ext4";
    options = [
      "loop"
      "nofail"
    ];
  };

  # Manual one-off use only (borg mount/extract for the migration).
  environment.systemPackages = [ pkgs.borgbackup ];
}
