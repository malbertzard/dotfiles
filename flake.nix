{
  description = "Dotfiles monorepo (personal + devices)";

  inputs = {
    personal.url = "path:./personal";
    devices = {
      url = "path:./devices";
      inputs.personal.follows = "personal";
      inputs.nixpkgs.follows = "personal/nixpkgs";
      inputs.home-manager.follows = "personal/home-manager";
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
      #   home-manager switch --flake .#malbertzard@work-minimal-host
      #   sudo nixos-rebuild switch --flake .#private-nixos-host
      #   nix flake check
      homeConfigurations = personal.homeConfigurations;
      nixosConfigurations = devices.nixosConfigurations;
      overlays = personal.overlays;
      packages = personal.packages;
      devShells = personal.devShells;
      formatter = personal.formatter;
      homeManagerModules = personal.homeManagerModules;
      inherit (personal) lib;

      checks = mergeChecks (personal.checks or { }) (devices.checks or { });
    };
}
