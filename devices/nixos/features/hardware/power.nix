{ lib, pkgs, ... }:
{
  # Framework 13 AMD 7040 only exposes s2idle (not S3/deep). Do not set
  # mem_sleep_default=deep — that mode is unavailable on this machine.

  # Hibernation resume comes from disko (swap.resumeDevice = true).

  systemd.sleep.settings.Sleep = {
    AllowSuspend = "yes";
    AllowHibernation = "yes";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "yes";
    HibernateDelaySec = "90min";
  };

  services.logind = {
    lidSwitch = "suspend";
    lidSwitchExternalPower = "suspend";
    powerKey = "suspend";
    settings.Login = {
      IdleAction = "suspend";
      IdleActionSec = "30min";
    };
  };

  powerManagement.enable = true;
  powerManagement.cpuFreqGovernor = lib.mkDefault "powersave";

  environment.systemPackages = with pkgs; [
    powertop
    acpi
  ];
}
