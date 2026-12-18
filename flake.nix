{
  description = "Dotfiles monorepo (personal + devices)";

  inputs = {
    # Only for the root-level checks below (formatting + shellcheck);
    # follows personal/nixpkgs so no second nixpkgs rev enters the lock.
    nixpkgs.follows = "personal/nixpkgs";
    personal.url = "path:./personal";
    devices = {
      url = "path:./devices";
      inputs.personal.follows = "personal";
      inputs.nixpkgs.follows = "personal/nixpkgs";
      inputs.home-manager.follows = "personal/home-manager";
      inputs.plasma-manager.follows = "personal/plasma-manager";
    };
  };

  outputs =
    {
      nixpkgs,
      personal,
      devices,
      ...
    }:
    let
      mergeChecks =
        a: b: builtins.mapAttrs (system: _: (a.${system} or { }) // (b.${system} or { })) (a // b);
      mergedChecks = mergeChecks (personal.checks or { }) (devices.checks or { });
      # Root-tree checks the child flakes cannot see (their sources are
      # subtrees): this flake.nix itself and the top-level scripts.
      rootPkgs = import nixpkgs { system = "x86_64-linux"; };
      rootChecks = {
        formatting-root =
          rootPkgs.runCommand "nixfmt-root-check"
            {
              nativeBuildInputs = [ rootPkgs.nixfmt ];
            }
            ''
              nixfmt --check ${./flake.nix}
              touch $out
            '';

        shellcheck-scripts =
          rootPkgs.runCommand "shellcheck-scripts"
            {
              nativeBuildInputs = [ rootPkgs.shellcheck ];
            }
            ''
              shellcheck --shell=bash \
                ${./scripts/install-fresh.sh} \
                ${./scripts/setup-nix.sh} \
                ${./scripts/update-ventoy-iso.sh} \
                ${./scripts/update-overlays.sh} \
                ${./devices/tests/impermanence-rollback.sh} \
                ${./devices/nixos/features/system/rollback-parser.sh} \
                ${./.githooks/pre-commit}
              touch $out
            '';
      };
    in
    {
      # Prefer this facade:
      #   home-manager switch --flake .#malbertzard@private-daedalus-host
      #   sudo nixos-rebuild switch --flake .#private-daedalus-host
      #   nix flake check
      inherit (personal) homeConfigurations;
      inherit (devices) nixosConfigurations;
      inherit (personal) overlays;
      inherit (personal) packages;
      inherit (personal) devShells;
      inherit (personal) formatter;
      inherit (personal) legacyPackages;
      inherit (personal) lib;

      checks = mergedChecks // {
        x86_64-linux = (mergedChecks.x86_64-linux or { }) // rootChecks;
      };
    };
}
