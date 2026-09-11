{ config, pkgs, agenix, ... }:
{
  age.identityPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

  age.secrets = {
    password-malbertzard.file = ../../../secrets/password-malbertzard.age;
    password-root.file = ../../../secrets/password-root.age;
  };

  environment.systemPackages = [ agenix.packages.${pkgs.system}.default ];

  # Host keys must exist for age.identityPaths.
  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = true;
    hostKeys = [
      {
        path = "/etc/ssh/ssh_host_ed25519_key";
        type = "ed25519";
      }
    ];
  };
}
