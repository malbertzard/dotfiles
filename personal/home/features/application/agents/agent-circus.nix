# Sandbox defaults for agent-circus. The package comes from agent-tools.nix.
_: {
  xdg.configFile."agent-circus/config.toml".text = ''
    # Shadow common secret files so they are not visible inside agent containers.
    # Paths are workspace-relative; never run with workspace $HOME or the
    # whole home (incl. ~/.ssh) is the mount.
    shadow = [".env", ".env.local", ".env.development", ".env.production", ".ssh/id_ed25519"]

    [runtime]
    engine = "docker"

    [git]
    config_path = "~/.config/git/config"

    [logging]
    level = "INFO"
  '';
}
