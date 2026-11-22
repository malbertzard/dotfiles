# GUI settings for the disko-backed Hyprland VM. vm-gui.nix cannot be reused:
# it injects a fake root filesystem that would override disko's subvolumes.
{ host, ... }:
{
  services.qemuGuest.enable = true;
  services.getty.autologinUser = host.user;
  services.displayManager.autoLogin = {
    enable = true;
    user = host.user;
  };

  virtualisation.vmVariantWithDisko.virtualisation.resolution = {
    x = 1600;
    y = 900;
  };
}
