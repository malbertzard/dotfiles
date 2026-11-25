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
    then [ ../../home/flavors/minimal ]
    else [ ]
  );
}
