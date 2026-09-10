{ pkgs, ... }:
let
  skills = "${pkgs.emacs-skills}/share/emacs-skills/skills";
in
{
  home.packages = with pkgs; [
    agent-circus
    emacs-skills
    lean-ctx
  ];

  # Agent Skills (agentskills.io): emacsclient-backed helpers reduce prompt dumps.
  # Claude Code looks under ~/.claude/skills; Cursor/portable agents under ~/.agents/skills.
  home.file.".claude/skills".source = skills;
  home.file.".agents/skills".source = skills;

  # Conservative agent-circus defaults: shadow secrets, prefer Docker, no host-config.
  # Cursor is not a circus service yet — Emacs keeps it on the host (see init.org).
  xdg.configFile."agent-circus/config.toml".text = ''
    # Shadow common secret files so they are not visible inside agent containers.
    shadow = [".env", ".env.local", ".env.development", ".env.production"]

    [runtime]
    engine = "docker"

    [git]
    config_path = "~/.gitconfig"

    [logging]
    level = "INFO"
  '';

  # lean-ctx: use read-path / MCP compression only. Do not enable the API proxy
  # (that would MITM model traffic). Defaults are local-first and fine as-is.
  home.sessionVariables = {
    LEAN_CTX = "${pkgs.lean-ctx}/bin/lean-ctx";
  };
}
