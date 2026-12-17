# Agenix secrets, encrypted to the SSH host key (identity: /etc/ssh/ssh_host_ed25519_key,
# persisted via impermanence /etc/ssh). Public key: devices/ssh/. The private
# key never enters the repo — the install script places a copy into the
# target before first activation. Imported only by the real host; guests
# keep their throwaway inline hash.
{ host, lib, ... }:
let
  secretsDir = ../../../secrets;
  ageUsers = lib.filter (u: u ? useAgeSecrets) host.users;
in
{
  # Agenix creates ~/.ssh as root during activation; tmpfiles (runs at boot,
  # before login) keeps it user-owned.
  systemd.tmpfiles.rules = [
    "d /home/${host.user}/.ssh 0700 ${host.user} users - -"
  ];

  age = {
    identityPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
    secrets =
      lib.genAttrs (map (u: "password-${u.name}") ageUsers) (name: {
        file = "${secretsDir}/${name}.age";
      })
      // lib.optionalAttrs (host ? rootUseAgeSecrets) {
        password-root.file = "${secretsDir}/password-root.age";
      }
      // {
        borg-passphrase = {
          file = "${secretsDir}/borg-passphrase.age";
          owner = host.user;
          mode = "0400";
        };
        ssh-id-ed25519 = {
          file = "${secretsDir}/ssh-id-ed25519.age";
          owner = host.user;
          mode = "0600";
          path = "/home/${host.user}/.ssh/id_ed25519";
        };
      };
  };
}
