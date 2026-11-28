# Rust setup from rust-overlay: rustup-style components and cross targets,
# declared in the flake instead of installed by hand.
{ pkgs, ... }:
let
  # Edit this list to add a target (rustup target add equivalent).
  targets = [
    "wasm32-unknown-unknown"
    "wasm32-wasip1"
    "aarch64-unknown-linux-gnu"
    "aarch64-unknown-linux-musl"
    "x86_64-unknown-linux-musl"
    "x86_64-pc-windows-gnu"
  ];

  # rustup component add equivalent.
  extensions = [
    "rust-src"
    "rustfmt"
    "clippy"
    "llvm-tools-preview"
  ];

  stable = pkgs.rust-bin.stable."1.99.0".default.override {
    inherit targets extensions;
  };

  # Second toolchain without taking over `cargo`/`rustc` in PATH.
  nightly = pkgs.rust-bin.nightly."2026-11-16".minimal.override {
    targets = [ "wasm32-unknown-unknown" ];
    extensions = [ "rust-src" ];
  };
in
{
  home.packages = [
    stable
    pkgs.rust-analyzer
    (pkgs.writeShellScriptBin "cargo+nightly" ''exec ${nightly}/bin/cargo "$@"'')
    (pkgs.writeShellScriptBin "rustc+nightly" ''exec ${nightly}/bin/rustc "$@"'')
  ];

  programs.cargo = {
    enable = true;
    package = null; # cargo comes from the pinned toolchain above.
    settings = {
      net.git-fetch-with-cli = true;
      alias = {
        b = "build";
        c = "check";
        r = "run";
        t = "test";
        f = "fmt";
      };
    };
  };
}
