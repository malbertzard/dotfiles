{ profile ? null, ... }:
{
  imports = [
    (
      if profile == null
      then ../../home/base.nix
      else ../../home/profiles/${profile}.nix
    )
  ] ++ (
    if profile == null
    then [
      ../../home/flavors/desktop-minimal
      ../../home/flavors/development
      ../../home/flavors/workstation
    ]
    else [ ]
  );
}
