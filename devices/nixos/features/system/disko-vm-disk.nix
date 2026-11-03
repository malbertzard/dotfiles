# GPT + dual LUKS (system / home) + LVM: btrfs root/nix/persist + swap (hibernate).
# Home LUKS is separate so a second OS can unlock only /home.
# vmWithDisko formats both LUKS with passphrase "disko".
{
  disko.memSize = 4096; # MiB; must be <= swap LV for hibernation

  disko.devices = {
    disk.main = {
      type = "disk";
      device = "/dev/vda";
      imageSize = "20G";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            size = "512M";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };
          luks-system = {
            size = "14G";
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
        # >= disko.memSize; resumeDevice wires boot.resumeDevice.
        swap = {
          size = "4G";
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
