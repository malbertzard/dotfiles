# Shared disko layout: GPT + dual LUKS (system / home) + LVM with btrfs
# @root/@nix/@persist and swap (hibernate). Home LUKS is separate so /home
# can be unlocked and mounted by another install. Callers pass device and
# partition sizes; everything else is identical between disk and VM guest.
{
  device,
  espSize,
  systemSize,
  swapSize,
  imageSize ? null,
  memSize ? null,
}:
{
  disko =
    (if memSize == null then { } else { inherit memSize; })
    // {
      devices = {
        disk.main = {
          type = "disk";
          inherit device;
        }
        // (if imageSize == null then { } else { inherit imageSize; })
        // {
          content = {
            type = "gpt";
            partitions = {
              ESP = {
                size = espSize;
                type = "EF00";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  mountpoint = "/boot";
                  mountOptions = [ "umask=0077" ];
                };
              };
              luks-system = {
                size = systemSize;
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
            # >= RAM (real host) or disko.memSize (guest) for hibernation;
            # resumeDevice wires boot.resumeDevice.
            swap = {
              size = swapSize;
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
    };
}
