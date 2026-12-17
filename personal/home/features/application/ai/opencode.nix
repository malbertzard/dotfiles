# OpenCode CLI config. The ponytail plugin supplies the laziness skills/modes.
# Skills under ~/.agents/skills are discovered automatically by OpenCode.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  # serena is installed outside this repo. The wrapper decides at runtime
  # (not eval time, so cross-machine builds stay correct): present binary
  # is exec'd with the configured args, missing one fails fast and loud.
  serenaMcp = pkgs.writeShellScriptBin "serena-mcp" ''
    SERENA="$HOME/.local/bin/serena"
    if [ ! -x "$SERENA" ]; then
      echo "serena-mcp: $SERENA not installed; skipping serena server" >&2
      exit 1
    fi
    exec "$SERENA" "$@"
  '';
in
{
  home.packages = [ serenaMcp ];

  xdg.configFile."opencode/opencode.jsonc".text = builtins.toJSON {
    "$schema" = "https://opencode.ai/config.json";
    plugins = [ "@dietrichgebert/ponytail@5.3.3" ];
    mcp.servers = {
      context7 = {
        type = "remote";
        url = "https://mcp.context7.com/mcp";
        timeout.startup = 30000;
      };
    }
    // lib.optionalAttrs (config.dotfiles.hostname == "private-daedalus-host") {
      serena = {
        type = "local";
        command = [
          "${lib.getExe serenaMcp}"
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
