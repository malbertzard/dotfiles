# Password hashes come from a local flake input outside this repo.
# Generate each with: mkpasswd -m sha-512
secretsPath:
let
  secrets = import "${secretsPath}/secrets.nix";
in
{
  default = "malbertzard";
  rootHashedPassword = secrets.rootHashedPassword;

  accounts = {
    malbertzard = {
      hashedPassword = secrets.userHashedPassword;
    };
  };
}
