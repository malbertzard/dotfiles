# Recipients for the agenix CLI only — not imported by NixOS.
# Encrypt/edit from devices/secrets with:
#   nix run github:ryantm/agenix -- -e password-malbertzard.age \
#     -i ../ssh/ssh_host_ed25519_key
let
  # Host identity (devices/ssh/ssh_host_ed25519_key.pub). Private key is
  # installed to /etc/ssh/ and referenced by age.identityPaths.
  nixos = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFQK2pJSZ/TwGYuCDJXxoWDSRaXah9+f8za4pQMK6jYw nixos-host";
in
{
  "password-malbertzard.age".publicKeys = [ nixos ];
  "password-root.age".publicKeys = [ nixos ];
}
