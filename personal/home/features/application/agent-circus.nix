# Sandbox defaults for agent-circus. The package comes from agent-tools.nix.
{ ... }:
{
  xdg.configFile."agent-circus/config.toml".text = ''
    # Shadow common secret files so they are not visible inside agent containers.
    shadow = [".env", ".env.local", ".env.development", ".env.production"]

    [runtime]
    engine = "docker"

    [git]
    config_path = "~/.config/git/config"

    [logging]
    level = "INFO"
  '';
}
