{ pkgs, config, ... }:
let
  agents = ../../../config/agents;
  # Merge upstream emacs-skills with personal skills under config/agents/skills/.
  skills = pkgs.symlinkJoin {
    name = "agent-skills";
    paths = [
      "${pkgs.emacs-skills}/share/emacs-skills/skills"
      "${agents}/skills"
    ];
  };
in
{
  home.packages = with pkgs; [
    agent-circus
    emacs-skills
    lean-ctx
  ];

  # Agent Skills (agentskills.io): emacsclient helpers + personal skills (e.g. locus).
  # Claude Code looks under ~/.claude/skills; Cursor/portable agents under ~/.agents/skills.
  home.file.".claude/skills".source = skills;
  home.file.".agents/skills".source = skills;

  # Shared agent kit (constitution, rules, modes) — readable by every agent.
  # Source of truth: personal/config/agents/ (same as other program configs).
  home.file.".agents/AGENTS.md".source = "${agents}/AGENTS.md";
  home.file.".agents/CONSTITUTION.md".source = "${agents}/CONSTITUTION.md";
  home.file.".agents/RULES.md".source = "${agents}/RULES.md";
  home.file.".agents/modes".source = "${agents}/modes";
  home.file.".agents/README.md".source = "${agents}/README.md";

  # Claude Code user memory: point at the same entry file.
  home.file.".claude/CLAUDE.md".source = "${agents}/AGENTS.md";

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
    # Canonical personal agent instructions (constitution / rules / modes).
    AGENTS_HOME = "${config.home.homeDirectory}/.agents";
  };
}
