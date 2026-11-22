#!/usr/bin/env bash
# Pull the newest emacs-overlay and rust-overlay into all three lock files.
# Normal builds stay on the pinned commits until you run this.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)

echo "Updating personal/flake.lock..."
(cd "$ROOT/personal" && nix flake update emacs-overlay rust-overlay)

echo "Updating devices/flake.lock..."
(cd "$ROOT/devices" && nix flake update personal/emacs-overlay personal/rust-overlay)

echo "Updating flake.lock..."
(cd "$ROOT" && nix flake update personal/emacs-overlay personal/rust-overlay)

echo "Overlays updated. Run: nix flake check"
