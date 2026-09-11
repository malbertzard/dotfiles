{
  description = "Device / NixOS system configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.darwin.follows = "";
      inputs.home-manager.follows = "home-manager";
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
      agenix,
      personal,
      ...
    }:
    let
      inherit (nixpkgs) lib;
      hosts = import ./hosts.nix { personalHosts = personal.lib.hosts; };

      mkNixosSystem =
        _: host:
        nixpkgs.lib.nixosSystem {
          system = host.arch;
          specialArgs = {
            inherit host personal agenix;
          };
          modules = [
            agenix.nixosModules.default
            ./hosts/${host.dir}/configuration.nix
            nixos-hardware.nixosModules.${host.hardware}
            { nixpkgs.overlays = [ personal.overlays.default ]; }
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = {
                inherit host personal;
              };
              home-manager.users.${host.user} = {
                imports = [ personal.homeManagerModules.${host.dir} ];
              };
            }
          ];
        };

      nixosConfigurations = lib.mapAttrs' (
        name: host: lib.nameValuePair host.hostname (mkNixosSystem name host)
      ) hosts;

      systems = lib.unique (map (h: h.arch) (lib.attrValues hosts));
    in
    {
      inherit nixosConfigurations;

      checks = lib.genAttrs systems (
        system:
        lib.mapAttrs' (
          _: host:
          lib.nameValuePair "nixos-${host.hostname}"
            self.nixosConfigurations.${host.hostname}.config.system.build.toplevel
        ) (lib.filterAttrs (_: h: h.arch == system) hosts)
      );
    };
}
