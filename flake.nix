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
      personal,
      devices,
      ...
    }:
    {
      # Facade so existing commands keep working from the repo root:
      #   home-manager switch --flake .#malbertzard@debian
      #   sudo nixos-rebuild switch --flake .#nixos
      homeConfigurations = personal.homeConfigurations;
      nixosConfigurations = devices.nixosConfigurations;
      overlays = personal.overlays;
      homeManagerModules = personal.homeManagerModules;
      inherit (personal) lib;
    };
}
