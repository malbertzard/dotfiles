#!/usr/bin/env bash
# Pull the newest overlays and Noctalia into all three lock files.
# Normal builds stay on the pinned commits until you run this.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)

echo "Updating personal/flake.lock..."
(cd "$ROOT/personal" && nix flake update emacs-overlay rust-overlay noctalia)

echo "Updating devices/flake.lock..."
(cd "$ROOT/devices" && nix flake update personal/emacs-overlay personal/rust-overlay personal/noctalia)

echo "Updating flake.lock..."
(cd "$ROOT" && nix flake update personal/emacs-overlay personal/rust-overlay personal/noctalia)

echo "Overlays updated. Run: nix flake check"
