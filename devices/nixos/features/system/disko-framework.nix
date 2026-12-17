# GPT + dual LUKS (system / home) + LVM: btrfs root/nix/persist + swap (hibernate).
# Same partition names/layout as the VM setup (lib/disko-layout.nix), sized
# for the Framework NVMe. LUKS passphrases are entered interactively by
# `disko --mode install` (same passphrase for both).
import ../../lib/disko-layout.nix {
  # WD Black SN770 (verified by-id; never guess nvme0n1).
  device = "/dev/disk/by-id/nvme-WD_BLACK_SN770_500GB_24160G800944";
  espSize = "1G";
  systemSize = "128G";
  swapSize = "16G"; # >= RAM for hibernation
}
