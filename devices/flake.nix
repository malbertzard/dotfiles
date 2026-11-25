{
  description = "Device / NixOS system configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia-plugins = {
      url = "github:noctalia-dev/official-plugins";
      flake = false;
    };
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
      noctalia,
      noctalia-plugins,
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
            inherit host personal noctalia;
            displaylink = host.displaylink or true;
          };
          modules = [
            (host.configuration or ./hosts/${host.hostname}/configuration.nix)
            noctalia.nixosModules.default
            disko.nixosModules.disko
            impermanence.nixosModules.impermanence
            { nixpkgs.overlays = [ personal.overlays.default ]; }
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = {
                inherit host personal noctalia noctalia-plugins;
              };
              home-manager.users = lib.genAttrs (map (u: u.name) host.users) (
                name:
                {
                  imports = [
                    personal.legacyPackages.x86_64-linux.homeManagerModules.${host.profile}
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

    in
    {
      inherit nixosConfigurations;

      checks = lib.genAttrs [ "x86_64-linux" ] (
        system:
        lib.mapAttrs' (
          _: host:
          lib.nameValuePair "nixos-${host.hostname}"
            self.nixosConfigurations.${host.hostname}.config.system.build.toplevel
        ) (
          lib.filterAttrs (
            _: h:
            h.arch == system && ((h.configuration or null) == null)
          ) hosts
        )
      );
    };
}
