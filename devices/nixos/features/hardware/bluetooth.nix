{ config, ... }:
{
  hardware.bluetooth = {
    enable = true;
    # Start powered down; Blueman or a connected device can enable it on demand.
    powerOnBoot = false;
    settings = {
      General = {
        Name = "Computer";
        ControllerMode = "dual";
      };
      Policy = { AutoEnable = "false"; };
    };
  };

  # Bluetooth management GUI.
  services.blueman.enable = true;
}
