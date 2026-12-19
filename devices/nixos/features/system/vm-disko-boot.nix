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
          # this disk survives; detect exactly that and recreate instead
          # of dying in QEMU (other check failures mean the disk is in
          # use or corrupt - stop rather than destroy it).
          check_out="$(${pkgs.qemu_kvm}/bin/qemu-img check "$tmp/main.qcow2" 2>&1)" && check_rc=0 || check_rc=$?
          if [ "$check_rc" -ne 0 ]; then
            case "$check_out" in
              *"backing file"*)
                echo "Backing image gone - recreating $tmp/main.qcow2 from ${images}/main.qcow2 (guest state reset)"
                ${pkgs.coreutils}/bin/rm -f "$tmp/main.qcow2"
                ;;
              *)
                echo "$check_out" >&2
                exit 1
                ;;
            esac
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
