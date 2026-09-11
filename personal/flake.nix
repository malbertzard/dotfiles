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
      inherit (nixpkgs) lib;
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

      homeConfigurations = lib.mapAttrs' (
        _: host:
        lib.nameValuePair "${host.user}@${host.hostname}" (mkHomeConfiguration host)
      ) hosts;

      systems = lib.unique (map (h: h.arch) (lib.attrValues hosts));
    in
    {
      overlays.default = lib.composeManyExtensions [
        (import ./overlays/pkgs.nix)
        emacs-overlay.overlays.default
        rust-overlay.overlays.default
        # After emacs-overlay so our recipes land in its package set.
        (import ./overlays/emacs-packages.nix)
      ];

      # Keyed by host.dir so devices can import personal.homeManagerModules.${host.dir}.
      homeManagerModules = lib.mapAttrs' (
        _: host: lib.nameValuePair host.dir (import ./hosts/${host.dir}/home.nix)
      ) hosts;

      inherit homeConfigurations;

      checks = lib.genAttrs systems (
        system:
        lib.mapAttrs' (
          name: cfg:
          lib.nameValuePair "home-${lib.replaceStrings [ "@" ] [ "-at-" ] name}" cfg.activationPackage
        ) (lib.filterAttrs (_: cfg: cfg.pkgs.stdenv.hostPlatform.system == system) homeConfigurations)
      );

      lib = {
        users = import ./users.nix;
        inherit hosts;
      };
    };
}
