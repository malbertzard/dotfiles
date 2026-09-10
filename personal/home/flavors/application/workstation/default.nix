{ pkgs, ... }:
{
  imports = [
  ];

  home = { packages = with pkgs;
    [
	  libreoffice
      qemu
      spotify
      gimp
	  inkscape
      krita
      zotero
      obsidian
      firefox-bin
      chromium
      blender
      orca-slicer
      freecad
	  openscad
	  openscad-lsp
      audacity
      signal-desktop
	  code-cursor
	  cursor-cli
      kdePackages.filelight
    ]
    ++ mkLinuxOnly [
    ]; };
}
