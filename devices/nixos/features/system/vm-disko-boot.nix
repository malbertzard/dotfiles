# Persistent qcow for vmWithDisko (hibernate → reboot). Reset: rm -rf .nixos-vm/<hostname>
{
  config,
  lib,
  pkgs,
  ...
}:
{
  virtualisation.vmVariantWithDisko = {
    virtualisation.fileSystems."/persist".neededForBoot = true;
    virtualisation.fileSystems."/home".neededForBoot = true;
  };

  # Stock vmWithDisko uses a throwaway overlay; keep one under .nixos-vm/<hostname>/.
  system.build.vmWithDisko =
    let
      variant = config.virtualisation.vmVariantWithDisko;
      images = variant.system.build.diskoImages;
      vm = variant.system.build.vm;
    in
    lib.mkForce (
      pkgs.writeShellScriptBin "disko-vm" ''
        set -efu
        export tmp="''${NIXOS_VM_STATE:-$PWD/.nixos-vm/${config.networking.hostName}}"
        ${pkgs.coreutils}/bin/mkdir -p "$tmp"
        if [ -f "$tmp/main.qcow2" ]; then
          # The COW backing image lives in the store and can be GC'd while
          # this disk survives; detect exactly that (backing path from
          # qemu-img info missing on disk) and recreate instead of dying
          # in QEMU. Any other failure (corrupt or in use) stops here
          # rather than destroying guest state.
          info_out="$(${pkgs.qemu_kvm}/bin/qemu-img info --output=json "$tmp/main.qcow2" 2>/dev/null)" || {
            echo "qemu-img info failed for $tmp/main.qcow2 (corrupt or in use); refusing to touch it" >&2
            exit 1
          }
          backing_file="$(printf '%s' "$info_out" | ${pkgs.gnugrep}/bin/grep -o '"backing-filename": "[^"]*"' | ${pkgs.coreutils}/bin/head -n 1 | ${pkgs.coreutils}/bin/cut -d'"' -f4)"
          if [ -n "$backing_file" ] && [ ! -e "$backing_file" ]; then
            echo "Backing image $backing_file gone - recreating $tmp/main.qcow2 from ${images}/main.qcow2 (guest state reset)"
            ${pkgs.coreutils}/bin/rm -f "$tmp/main.qcow2"
          fi
        fi
        if [ ! -f "$tmp/main.qcow2" ]; then
          ${pkgs.qemu_kvm}/bin/qemu-img create -f qcow2 \
            -b ${images}/main.qcow2 -F qcow2 "$tmp/main.qcow2"
        fi
        echo "Persistent disk: $tmp/main.qcow2 (rm -rf $tmp to reset)"
        set +f
        ${vm}/bin/run-*-vm "$@"
      ''
    );
}
