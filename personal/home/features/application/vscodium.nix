# VSCodium: the FOSS build of VS Code. Extensions come from nixpkgs,
# so no overlay is needed (pkgs.vscode-extensions already exists).
{ pkgs, ... }:
{
  programs.vscodium = {
    enable = true;
    profiles.default.extensions = with pkgs.vscode-extensions; [
      rust-lang.rust-analyzer
      tamasfe.even-better-toml
      redhat.vscode-yaml
      editorconfig.editorconfig
    ];
  };
}
