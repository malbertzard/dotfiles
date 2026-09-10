{
  description = "Personal settings, home-manager, and dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      emacs-overlay,
      rust-overlay,
      ...
    }:
    let
      hosts = import ./hosts.nix;

      mkHomeConfiguration =
        host:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            system = host.arch;
            config.allowUnfree = true;
            overlays = [ self.overlays.default ];
          };
          extraSpecialArgs = {
            inherit host;
          };
          modules = [
            ./hosts/${host.dir}/home.nix
          ];
        };
    in
    {
      overlays.default = nixpkgs.lib.composeManyExtensions [
        (import ./overlays/pkgs.nix)
        emacs-overlay.overlays.default
        rust-overlay.overlays.default
        # After emacs-overlay so our recipes land in its package set.
        (import ./overlays/emacs-packages.nix)
      ];

      homeManagerModules = {
        nixos = import ./hosts/nixos/home.nix;
        debian = import ./hosts/debian/home.nix;
        popos = import ./hosts/popos/home.nix;
      };

      homeConfigurations = {
        "${hosts.debian.user}@${hosts.debian.hostname}" = mkHomeConfiguration hosts.debian;
        "${hosts.popos.user}@${hosts.popos.hostname}" = mkHomeConfiguration hosts.popos;
        "${hosts.nixos.user}@${hosts.nixos.hostname}" = mkHomeConfiguration hosts.nixos;
      };

      lib = {
        users = import ./users.nix;
        inherit hosts;
      };
    };
}
