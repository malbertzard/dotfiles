# OpenCode CLI config. The ponytail plugin supplies the laziness skills/modes.
# Skills under ~/.agents/skills are discovered automatically by OpenCode.
{ config, lib, ... }:
{
  xdg.configFile."opencode/opencode.jsonc".text = builtins.toJSON {
    "$schema" = "https://opencode.ai/config.json";
    plugins = [ "@dietrichgebert/ponytail@5.3.3" ];
    mcp.servers = {
      context7 = {
        type = "remote";
        url = "https://mcp.context7.com/mcp";
        timeout.startup = 30000;
      };
    } // lib.optionalAttrs (lib.elem config.dotfiles.hostname [
      "private-prometheus-host"
      "private-daedalus-host"
    ]) {
      # serena is installed outside this repo and only exists on the laptop.
      serena = {
        type = "local";
        command = [
          "${config.home.homeDirectory}/.local/bin/serena"
          "start-mcp-server"
          "--context"
          "ide"
          "--project-from-cwd"
          "--open-web-dashboard"
          "false"
        ];
        timeout = {
          startup = 60000;
          execution = 60000;
        };
      };
    };
  };
}
