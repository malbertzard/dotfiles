# Weekly TRIM via fstrim.timer. The LUKS volumes keep allowDiscards=true
# (see devices/nixos/lib/disko-layout.nix) because discards cannot pass
# dm-crypt without it; periodic trimming replaces continuous discard
# mount churn. See docs/OPERATIONS.md "Disk unlock (TPM2) and TRIM".
_: {
  services.fstrim.enable = true;
}
