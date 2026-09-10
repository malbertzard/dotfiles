{
  description = "Device / NixOS system configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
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
      personal,
      ...
    }:
    let
      hosts = import ./hosts.nix;
      host = hosts.nixos;
    in
    {
      nixosConfigurations.${host.hostname} = nixpkgs.lib.nixosSystem {
        system = host.arch;
        specialArgs = {
          inherit host personal;
        };
        modules = [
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
              imports = [ personal.homeManagerModules.nixos ];
            };
          }
        ];
      };
    };
}
