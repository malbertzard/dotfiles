{
  description = "Device / NixOS system configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    impermanence = {
      url = "github:nix-community/impermanence";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    personal = {
      url = "path:../personal";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
      # One stylix node for the monorepo (same rev in both child flakes).
      inputs.stylix.follows = "stylix";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nixos-hardware,
      plasma-manager,
      stylix,
      disko,
      impermanence,
      agenix,
      personal,
      ...
    }:
    let
      inherit (nixpkgs) lib;

      hosts = import ./hosts.nix {
        personalHosts = personal.lib.hosts;
      };

      mkNixosSystem =
        _: host:
        nixpkgs.lib.nixosSystem {
          system = host.arch;
          specialArgs = {
            inherit host personal;
            displaylink = host.displaylink or true;
          };
          modules = [
            (host.configuration or ./hosts/${host.hostname}/configuration.nix)
            disko.nixosModules.disko
            impermanence.nixosModules.impermanence
            agenix.nixosModules.default
            { nixpkgs.overlays = [ personal.overlays.default ]; }
            stylix.nixosModules.stylix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = {
                  inherit host personal plasma-manager;
                };
                users = lib.genAttrs (map (u: u.name) host.users) (name: {
                  imports = [
                    personal.legacyPackages.${host.arch}.homeManagerModules.${host.profile}
                  ];
                  config.dotfiles = {
                    user = name;
                    inherit (host) arch hostname;
                    gitSigning = name == host.user && (host.gitSigning or false);
                  };
                });
              };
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
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        # Every host gets a toplevel check, including the live ISO host
        # (whose full ISO image is only built by update-ventoy-iso.sh).
        (lib.mapAttrs' (
          _: host:
          lib.nameValuePair "nixos-${host.hostname}"
            self.nixosConfigurations.${host.hostname}.config.system.build.toplevel
        ) (lib.filterAttrs (_: h: h.arch == system) hosts))
        // {
          # Boot-critical rollback deletion logic (parser + tree delete).
          impermanence-rollback-test =
            pkgs.runCommand "impermanence-rollback-test"
              {
                nativeBuildInputs = [
                  pkgs.coreutils
                  pkgs.findutils
                  pkgs.gawk
                  pkgs.gnused
                ];
              }
              ''
                work=$PWD/work
                mkdir -p $work/devices/tests $work/devices/nixos/features/system
                cp ${./tests/impermanence-rollback.sh} $work/devices/tests/impermanence-rollback.sh
                cp ${./nixos/features/system/rollback-parser.sh} $work/devices/nixos/features/system/rollback-parser.sh
                bash $work/devices/tests/impermanence-rollback.sh
                touch $out
              '';

          formatting-devices =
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
    };
}
