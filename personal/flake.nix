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
    # Local password hashes. Keep outside this repo; see secrets.example.nix.
    secrets = {
      url = "path:/home/malbertzard/code/proj/dotfiles-secrets";
      flake = false;
    };
    # Local EULA-gated archives. Keep outside this repo; see OPERATIONS.md.
    files = {
      url = "path:/home/malbertzard/code/proj/dotfiles-files";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      emacs-overlay,
      rust-overlay,
      secrets,
      files,
      ...
    }:
    let
      inherit (nixpkgs) lib;
      hosts = import ./hosts.nix secrets;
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
            inherit host;
            user = account.name;
            profile = account.profile or null;
          };
          modules = [
            {
              config.dotfiles = {
                user = account.name;
                inherit (host) arch hostname;
                gitSigning = (account.name == host.user) && (host.gitSigning or false);
              };
            }
            (
              if builtins.pathExists ./hosts/${host.dir}/home.nix
              then ./hosts/${host.dir}/home.nix
              else profiles.${account.profile or "private"}
            )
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

      systems = lib.unique (map (h: h.arch) (lib.attrValues hosts));

      # Host modules are keyed by host.dir for devices. Profiles are keyed by
      # name so another flake can import them from legacyPackages.
      homeManagerModules =
        (lib.mapAttrs' (
          _: host: lib.nameValuePair host.dir (import ./hosts/${host.dir}/home.nix)
        ) (lib.filterAttrs (_: host: builtins.pathExists ./hosts/${host.dir}/home.nix) hosts))
        // (lib.mapAttrs' (name: path: lib.nameValuePair name (import path)) profiles);
    in
    {
      overlays.default = lib.composeManyExtensions [
        (import ./overlays/pkgs.nix files)
        emacs-overlay.overlays.default
        rust-overlay.overlays.default
        # After the upstream overlays so our recipes land in its package set.
        (import ./overlays/emacs-packages.nix)
      ];

      inherit homeConfigurations;

      # Nix does not know a top-level `homeManagerModules` output, so expose the
      # modules under legacyPackages to keep `nix flake check` warning-free.
      legacyPackages = lib.genAttrs [ "x86_64-linux" ] (system: { inherit homeManagerModules; });

      # Tooling outputs are only built for the workstation architecture.
      formatter = lib.genAttrs [ "x86_64-linux" ] (
        system:
        (import nixpkgs { inherit system; }).nixfmt
      );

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
          opencode-desktop = pkgs.opencode-desktop;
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
            ] ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
              hyprland
              hyprpaper
            ];
            shellHook = ''
              echo "Dev shell ready. Home Manager: nix run .#home-manager -- switch --flake .#malbertzard@private-linux-host"
            '';
          };
        }
      );

      checks = lib.genAttrs [ "x86_64-linux" ] (
        system:
        lib.mapAttrs' (
          name: cfg:
          lib.nameValuePair "home-${lib.replaceStrings [ "@" ] [ "-at-" ] name}" cfg.activationPackage
        ) (lib.filterAttrs (_: cfg: cfg.pkgs.stdenv.hostPlatform.system == system) homeConfigurations)
      );

      lib = {
        users = import ./users.nix secrets;
        inherit hosts;
      };
    };
}
