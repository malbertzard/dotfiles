# Shared agent instructions and skills under ~/.agents for all agents.
{ pkgs, config, ... }:
let
  agents = ../../../../config/agents;
  skills = pkgs.symlinkJoin {
    name = "agent-skills";
    paths = [
      "${pkgs.emacs-skills}/share/emacs-skills/skills"
      "${agents}/skills"
    ];
  };
in
{
  home.file.".agents/skills".source = skills;

  home.file.".agents/AGENTS.md".source = "${agents}/AGENTS.md";
  home.file.".agents/CONSTITUTION.md".source = "${agents}/CONSTITUTION.md";
  home.file.".agents/RULES.md".source = "${agents}/RULES.md";
  home.file.".agents/modes".source = "${agents}/modes";
  home.file.".agents/README.md".source = "${agents}/README.md";

  home.sessionVariables.AGENTS_HOME = "${config.home.homeDirectory}/.agents";
}
