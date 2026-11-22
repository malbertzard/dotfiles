# Agent CLI tools. Instructions/skills live in agent-kit.nix,
# sandbox defaults in agent-circus.nix.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    agent-circus
    emacs-skills
    lean-ctx
  ];

  # lean-ctx: read-path / MCP compression only. No API proxy (would MITM model traffic).
  home.sessionVariables.LEAN_CTX = "${pkgs.lean-ctx}/bin/lean-ctx";
}
