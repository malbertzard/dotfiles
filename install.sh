#!/usr/bin/env bash
set -euo pipefail

source "uname.sh"

src="$(pwd)"
if [ "$linux_os" = "nixos" ]; then
  dst="/etc/nixos"
  sudo mkdir -p "$dst"
  sudo ln -sfn "$src/flake.nix" "$dst/flake.nix"
  sudo ln -sfn "$src/flake.lock" "$dst/flake.lock"
  sudo ln -sfn "$src/personal" "$dst/personal"
  sudo ln -sfn "$src/devices" "$dst/devices"
else
  dst="$HOME/.config/home-manager"
  mkdir -p "$dst"
  ln -sfn "$src/flake.nix" "$dst/flake.nix"
  ln -sfn "$src/flake.lock" "$dst/flake.lock"
  ln -sfn "$src/personal" "$dst/personal"
  ln -sfn "$src/devices" "$dst/devices"
fi
echo "generated soft links to $dst"
