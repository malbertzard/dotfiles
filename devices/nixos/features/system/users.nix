{
  config,
  lib,
  host,
  ...
}:

let
  ifGroupsExist = groups: builtins.filter (group: builtins.hasAttr group config.users.groups) groups;
in
{
  security.sudo.wheelNeedsPassword = false;

  users.mutableUsers = false;

  users.users = lib.mkMerge (
    map (u: {
      ${u.name} = {
        isNormalUser = true;
        inherit (u) uid hashedPassword;
        home = "/home/${u.name}";
        createHome = true;
        homeMode = "700";
        extraGroups = ifGroupsExist (u.extraGroups or [ ]);
      };
    }) host.users
    ++ [
      {
        root.hashedPassword = host.rootHashedPassword;
      }
    ]
  );
}
