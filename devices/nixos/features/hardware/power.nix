{ lib, pkgs, ... }:
{
  # Framework 13 AMD 7040 only exposes s2idle (not S3/deep). Do not set
  # mem_sleep_default=deep — that mode is unavailable on this machine.

  # Hibernation resume: boot.resumeDevice in hosts/nixos/hardware-configuration.nix.

  systemd.sleep.settings.Sleep = {
    AllowSuspend = "yes";
    AllowHibernation = "yes";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "yes";
    HibernateDelaySec = "90min";
  };

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "suspend";
    HandlePowerKey = "suspend";
    IdleAction = "suspend";
    IdleActionSec = "30min";
  };

  powerManagement.enable = true;
  # Let power-profiles-daemon own the governor on Framework AMD (nixos-hardware).
  # A forced "powersave" governor fights PPD and can worsen USB runtime PM under docks.

  environment.systemPackages = with pkgs; [
    powertop
    acpi
  ];
}
