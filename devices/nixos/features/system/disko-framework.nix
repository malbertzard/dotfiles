# GPT + dual LUKS (system / home) + LVM: btrfs root/nix/persist + swap (hibernate).
# Same partition names/layout as the former VM setup, sized for the Framework NVMe.
# Home LUKS is separate so /home can be unlocked and mounted by another install.
# LUKS passphrases are entered interactively by `disko --mode install` (same passphrase for both).
{
  disko.devices = {
    disk.main = {
      type = "disk";
      # WD Black SN770 (verified by-id; never guess nvme0n1).
      device = "/dev/disk/by-id/nvme-WD_BLACK_SN770_500GB_24160G800944";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            size = "1G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };
          luks-system = {
            size = "128G";
            content = {
              type = "luks";
              name = "cryptsystem";
              settings.allowDiscards = true;
              content = {
                type = "lvm_pv";
                vg = "sysvg";
              };
            };
          };
          luks-home = {
            size = "100%";
            content = {
              type = "luks";
              name = "crypthome";
              settings.allowDiscards = true;
              content = {
                type = "btrfs";
                extraArgs = [ "-f" ];
                subvolumes = {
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
    };

    lvm_vg.sysvg = {
      type = "lvm_vg";
      lvs = {
        # >= RAM (16 GiB) for hibernation; resumeDevice wires boot.resumeDevice.
        swap = {
          size = "16G";
          content = {
            type = "swap";
            resumeDevice = true;
          };
        };
        root = {
          size = "100%FREE";
          content = {
            type = "btrfs";
            extraArgs = [ "-f" ];
            subvolumes = {
              "@root" = {
                mountpoint = "/";
                mountOptions = [
                  "compress=zstd"
                  "noatime"
                ];
              };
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
            };
          };
        };
      };
    };
  };
}
