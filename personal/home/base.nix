{ host, ... }:
{
  home.username = host.user;
  home.homeDirectory = "/home/${host.user}";
  home.stateVersion = "24.11";
}
