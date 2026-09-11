{
  config,
  lib,
  host,
  ...
}:

let
  ifGroupsExist = groups: builtins.filter (group: builtins.hasAttr group config.users.groups) groups;

  # Primary interactive account for this host. Extend `host.users` later if needed;
  # every entry gets a stable UID and an agenix-backed password hash.
  normalUsers = host.users or [
    {
      name = host.user;
      uid = 1000;
    }
  ];

  passwordSecret = name: config.age.secrets."password-${name}" or null;
in
{
  security.sudo.wheelNeedsPassword = false;

  # Passwords come from agenix (see agenix.nix).
  users.mutableUsers = false;

  users.users = lib.mkMerge (
    map (
      u:
      let
        name = u.name;
        uid = u.uid;
        secret = passwordSecret name;
      in
      {
        ${name} = {
          isNormalUser = true;
          inherit uid;
          home = "/home/${name}";
          createHome = true;
          homeMode = "700";
          extraGroups = [
            "wheel"
          ]
          ++ ifGroupsExist [
            "docker"
            "networkmanager"
            "libvirtd"
          ];
          hashedPasswordFile = lib.mkIf (secret != null) secret.path;
        };
      }
    ) normalUsers
    ++ [
      {
        root.hashedPasswordFile = lib.mkIf (passwordSecret "root" != null) (
          passwordSecret "root"
        ).path;
      }
    ]
  );
}
