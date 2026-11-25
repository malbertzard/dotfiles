{
  description = "Dotfiles monorepo (personal + devices)";

  inputs = {
    personal.url = "path:./personal";
    devices = {
      url = "path:./devices";
      inputs.personal.follows = "personal";
      inputs.nixpkgs.follows = "personal/nixpkgs";
      inputs.home-manager.follows = "personal/home-manager";
      inputs.noctalia.follows = "personal/noctalia";
      inputs.noctalia-plugins.follows = "personal/noctalia-plugins";
    };
  };

  outputs =
    {
      self,
      personal,
      devices,
      ...
    }:
    let
      mergeChecks =
        a: b:
        builtins.mapAttrs (
          system: _: (a.${system} or { }) // (b.${system} or { })
        ) (a // b);
    in
    {
      # Prefer this facade:
      #   home-manager switch --flake .#malbertzard@private-daedalus-host
      #   sudo nixos-rebuild switch --flake .#private-daedalus-host
      #   nix flake check
      homeConfigurations = personal.homeConfigurations;
      nixosConfigurations = devices.nixosConfigurations;
      overlays = personal.overlays;
      packages = personal.packages;
      devShells = personal.devShells;
      formatter = personal.formatter;
      legacyPackages = personal.legacyPackages;
      inherit (personal) lib;

      checks = mergeChecks (personal.checks or { }) (devices.checks or { });
    };
}
