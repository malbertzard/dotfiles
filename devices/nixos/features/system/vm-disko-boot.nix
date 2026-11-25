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
