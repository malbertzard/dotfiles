{ profile ? null, ... }:
{
  imports = [
    (
      if profile == null
      then ../../home/profiles/minimal.nix
      else ../../home/profiles/${profile}.nix
    )
  ];
}
