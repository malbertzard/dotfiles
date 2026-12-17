# Same layout as the real host (lib/disko-layout.nix), sized for the VM
# image. vmWithDisko formats both LUKS with passphrase "disko".
import ../../lib/disko-layout.nix {
  device = "/dev/vda";
  imageSize = "20G";
  espSize = "512M";
  systemSize = "14G";
  swapSize = "4G";
  memSize = 4096; # MiB; must be <= swap LV for hibernation
}
