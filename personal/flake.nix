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
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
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
      plasma-manager,
      stylix,
      ...
    }:
    let
      inherit (nixpkgs) lib;
      hosts = import ./hosts.nix;
      profiles = import ./home/profiles.nix;

      mkHomeConfiguration =
        host: account:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            system = host.arch;
            config.allowUnfree = true;
            overlays = [ self.overlays.default ];
          };
          extraSpecialArgs = {
            inherit host plasma-manager;
            user = account.name;
          };
          modules = [
            {
              config.dotfiles = {
                user = account.name;
                inherit (host) arch hostname;
                gitSigning = (account.name == host.user) && (host.gitSigning or false);
              };
            }
            stylix.homeModules.stylix
            profiles.${host.profile}
          ];
        };

      # One Home Manager config per account on each host. A host with no
      # `accounts` list keeps its original single primary user.
      homeConfigurations = lib.listToAttrs (
        lib.concatMap (
          name:
          let
            host = hosts.${name};
            accounts = host.accounts or [ { name = host.user; } ];
          in
          map (account: {
            name = "${account.name}@${host.hostname}";
            value = mkHomeConfiguration host account;
          }) accounts
        ) (lib.attrNames hosts)
      );

      # Personal config is just profiles; where it runs is a devices concern.
      homeManagerModules = lib.mapAttrs (_: import) profiles;
    in
    {
      overlays.default = lib.composeManyExtensions [
        (import ./overlays/pkgs.nix)
        emacs-overlay.overlays.default
        rust-overlay.overlays.default
        # After the upstream overlays so our recipes land in its package set.
        (import ./overlays/emacs-packages.nix)
      ];

      inherit homeConfigurations;

      # Nix does not know a top-level `homeManagerModules` output, so expose the
      # modules under legacyPackages to keep `nix flake check` warning-free.
      legacyPackages = lib.genAttrs [ "x86_64-linux" ] (_system: {
        inherit homeManagerModules;
      });

      # Tooling outputs are only built for the workstation architecture.
      formatter = lib.genAttrs [ "x86_64-linux" ] (system: (import nixpkgs { inherit system; }).nixfmt);

      # Used by scripts/setup-nix.sh and: nix run FLAKE#opencode-desktop
      packages = lib.genAttrs [ "x86_64-linux" ] (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
            overlays = [ self.overlays.default ];
          };
        in
        {
          home-manager = home-manager.packages.${system}.home-manager;
          # Pinned age for scripts/install-fresh.sh's trial decrypt
          # (nix shell "$REPO#age") instead of the floating registry.
          inherit (pkgs) age opencode-desktop;
        }
      );

      # nix develop FLAKE#default
      devShells = lib.genAttrs [ "x86_64-linux" ] (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
            overlays = [ self.overlays.default ];
          };
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              git
              gh
              jq
              ripgrep
              fzf
              nixfmt
              lua
            ];
            shellHook = ''
              echo "Dev shell ready. Home Manager: nix run .#home-manager -- switch --flake .#malbertzard@private-daedalus-host"
            '';
          };
        }
      );

      checks = lib.genAttrs [ "x86_64-linux" ] (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        (lib.mapAttrs' (
          name: cfg:
          lib.nameValuePair "home-${lib.replaceStrings [ "@" ] [ "-at-" ] name}" cfg.activationPackage
        ) (lib.filterAttrs (_: cfg: cfg.pkgs.stdenv.hostPlatform.system == system) homeConfigurations))
        // {
          formatting-personal =
            pkgs.runCommand "nixfmt-check"
              {
                nativeBuildInputs = [ pkgs.nixfmt ];
              }
              ''
                nixfmt --check $(find ${./.} -name '*.nix')
                touch $out
              '';
        }
      );

      lib = {
        inherit hosts;
      };
    };
}
