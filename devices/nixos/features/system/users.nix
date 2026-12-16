{
  config,
  lib,
  host,
  ...
}:

{
  security.sudo.wheelNeedsPassword = true;

  users.mutableUsers = false;

  assertions = [
    {
      assertion = builtins.all (
        group: builtins.hasAttr group config.users.groups
      ) (lib.concatMap (u: u.extraGroups or [ ]) host.users);
      message = "A requested extraGroup does not exist on this host.";
    }
  ];

  users.users = lib.mkMerge (
    map (u: {
      ${u.name} = {
        isNormalUser = true;
        inherit (u) uid;
        home = "/home/${u.name}";
        createHome = true;
        homeMode = "700";
        extraGroups = u.extraGroups or [ ];
      }
      // (
        if u ? useAgeSecrets then
          { hashedPasswordFile = config.age.secrets."password-${u.name}".path; }
        else if u ? hashedPasswordFile then
          { inherit (u) hashedPasswordFile; }
        else
          { inherit (u) hashedPassword; }
      );
    }) host.users
    ++ [
      {
        root =
          if host ? rootUseAgeSecrets then
            { hashedPasswordFile = config.age.secrets.password-root.path; }
          else if host ? rootHashedPasswordFile then
            { hashedPasswordFile = host.rootHashedPasswordFile; }
          else
            { hashedPassword = host.rootHashedPassword; };
      }
    ]
  );
}
