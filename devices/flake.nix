{
  description = "Device / NixOS system configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    impermanence = {
      url = "github:nix-community/impermanence";
      inputs.nixpkgs.follows = "";
      inputs.home-manager.follows = "";
    };
    personal = {
      url = "path:../personal";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nixos-hardware,
      disko,
      impermanence,
      personal,
      ...
    }:
    let
      inherit (nixpkgs) lib;

      hosts = import ./hosts.nix {
        personalHosts = personal.lib.hosts;
        personalUsers = personal.lib.users;
      };

      mkNixosSystem =
        _: host:
        nixpkgs.lib.nixosSystem {
          system = host.arch;
          specialArgs = {
            inherit host personal;
            displaylink = host.displaylink or true;
          };
          modules = [
            (host.configuration or ./hosts/${host.dir}/configuration.nix)
            disko.nixosModules.disko
            impermanence.nixosModules.impermanence
            { nixpkgs.overlays = [ personal.overlays.default ]; }
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = {
                inherit host personal;
              };
              home-manager.users = lib.genAttrs (map (u: u.name) host.users) (
                name:
                let
                  account = lib.findFirst (u: u.name == name) { } host.users;
                in
                {
                  # Call the module with this user's profile so host extras stay.
                  imports = [
                    (personal.legacyPackages.${host.arch}.homeManagerModules.${host.dir} {
                      profile = account.profile or null;
                    })
                  ];
                  config.dotfiles = {
                    user = name;
                    inherit (host) arch hostname;
                    gitSigning = name == host.user && (host.gitSigning or false);
                  };
                }
              );
            }
          ]
          ++ lib.optional (host.hardware != null) nixos-hardware.nixosModules.${host.hardware};
        };

      nixosConfigurations = lib.mapAttrs' (
        name: host: lib.nameValuePair host.hostname (mkNixosSystem name host)
      ) hosts;

      systems = lib.unique (map (h: h.arch) (lib.attrValues hosts));
    in
    {
      inherit nixosConfigurations;

      # The real host needs an EULA-gated DisplayLink archive, so CI verifies
      # its evaluation but does not try to build it.
      checks = lib.genAttrs [ "x86_64-linux" ] (
        system:
        lib.mapAttrs' (
          _: host:
          lib.nameValuePair "nixos-${host.hostname}"
            self.nixosConfigurations.${host.hostname}.config.system.build.toplevel
        ) (
          lib.filterAttrs (
            _: h:
            h.arch == system && ((h.configuration or null) == null) && h.hostname != "private-nixos-host"
          ) hosts
        )
      );
    };
}
