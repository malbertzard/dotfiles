# System-only tools. Shared CLI tools come from Home Manager (cli/packages.nix).
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    vim
    curl
    dig
    fastfetch
    unzip
    lshw
    usbutils
    openconnect
  ];
}
