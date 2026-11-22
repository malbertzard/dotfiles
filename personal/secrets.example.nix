# Template for the local secret flake input.
# Create ../dotfiles-secrets/secrets.nix next to this repo and paste real hashes.
# Generate each with: mkpasswd -m sha-512
{
  userHashedPassword = "REPLACE_WITH_USER_HASH";
  rootHashedPassword = "REPLACE_WITH_ROOT_HASH";
}
