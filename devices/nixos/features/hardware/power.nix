{ lib, pkgs, ... }:
{
  # Framework 13 AMD 7040 only exposes s2idle (not S3/deep). Do not set
  # mem_sleep_default=deep — that mode is unavailable on this machine.

  # Hibernation resume: boot.resumeDevice in hosts/private-prometheus-host/hardware-configuration.nix.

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

  # Let PPD own CPU/platform tuning. Do not add TLP or powertop auto-tune on AMD 7040.
  services.power-profiles-daemon.enable = true;

  # PPD 0.30 can switch profile from battery/AC state on its own.
  systemd.services.ppd-battery-aware = {
    description = "Enable PPD battery-aware profile switching";
    after = [ "power-profiles-daemon.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${lib.getExe pkgs.power-profiles-daemon} configure-battery-aware --enable";
    };
  };

  # Compress swap pages before writing to the NVMe; lower swappiness for an SSD.
  boot.zswap = {
    enable = true;
    compressor = "zstd";
    maxPoolPercent = 20;
  };
  boot.kernel.sysctl."vm.swappiness" = 10;

  environment.systemPackages = with pkgs; [
    powertop
    acpi
  ];
}
