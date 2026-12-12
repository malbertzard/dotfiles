# Borg backup into a loop-mounted ext4 image on the external NTFS drive.
# The image stays on Externe (borg cannot use NTFS directly); it is mounted
# read-write at /mnt/borg-store, repo at /mnt/borg-store/repo. The repo was
# created ad-hoc on 2026-12-11 (archive pre-migration-2026-12-11, repokey
# BLAKE2b) — see docs/OPERATIONS.md "Borg backup".
{ ... }:
let
  secretsDir = "/home/malbertzard/code/proj/dotfiles-secrets";
in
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

  fileSystems."/mnt/borg-store" = {
    device = "/run/media/malbertzard/Externe/borg-store.img";
    fsType = "ext4";
    options = [
      "loop"
      "nofail"
    ];
  };

  services.borgbackup.jobs.home = {
    paths = [
      "/home/malbertzard"
      "/persist"
    ];
    # Same excludes as the pre-migration archive: caches, Trash and VM
    # disks are regenerable.
    exclude = [
      "/home/malbertzard/.cache"
      "/home/malbertzard/.nix-profile"
      "/home/malbertzard/.local/share/Trash"
      "/home/malbertzard/code/proj/dotfiles/.nixos-vm"
    ];
    repo = "/mnt/borg-store/repo";
    # External drive may be absent; never auto-init a fresh repo over it.
    doInit = false;
    removableDevice = true;
    encryption = {
      mode = "repokey-blake2";
      passCommand = "cat ${secretsDir}/borg-passphrase";
    };
    compression = "zstd,3";
    startAt = "daily";
    persistentTimer = true;
    user = "malbertzard";
    group = "users";
    # Repo path intentionally changes between manual (/tmp/opencode/borgimg)
    # and declarative (/mnt/borg-store) use; accept the relocation instead
    # of an interactive TAM prompt in the service.
    environment.BORG_RELOCATED_REPO_ACCESS_IS_OK = "yes";
    extraCreateArgs = [
      "--stats"
      "--checkpoint-interval"
      "1800"
    ];
    prune.keep = {
      daily = 7;
      weekly = 4;
      monthly = 6;
    };
  };
}
