{
  # Disk layout for Framework 13 (WD Black SN770 500GB).
  #
  # WARNING: applying this formats the disk. From a live ISO / recovery:
  #   sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko -- \
  #     --mode destroy,format,mount --flake /path/to/dotfiles#nixos
  # then nixos-install --flake /path/to/dotfiles#nixos
  #
  # Do not reboot into a generation that expects this layout until the disk is formatted.

  disko.devices = {
    disk.main = {
      type = "disk";
      device = "/dev/disk/by-id/nvme-WD_BLACK_SN770_500GB_24160G800944";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            priority = 1;
            name = "ESP";
            size = "1G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };

          # 14Gi RAM → 20G swap for reliable hibernate + resumeDevice
          swap = {
            priority = 2;
            name = "swap";
            size = "20G";
            content = {
              type = "swap";
              resumeDevice = true;
            };
          };

          root = {
            priority = 3;
            name = "root";
            size = "100%";
            content = {
              type = "btrfs";
              extraArgs = [ "-f" ];
              subvolumes = {
                "@nix" = {
                  mountpoint = "/nix";
                  mountOptions = [
                    "compress=zstd"
                    "noatime"
                  ];
                };
                "@persist" = {
                  mountpoint = "/persist";
                  mountOptions = [
                    "compress=zstd"
                    "noatime"
                  ];
                };
                # Developer laptop: keep $HOME across wipes; system stays ephemeral.
                "@home" = {
                  mountpoint = "/home";
                  mountOptions = [
                    "compress=zstd"
                    "noatime"
                  ];
                };
              };
            };
          };
        };
      };
    };

    nodev."/" = {
      fsType = "tmpfs";
      mountOptions = [
        "size=8G"
        "mode=755"
      ];
    };
  };
}
