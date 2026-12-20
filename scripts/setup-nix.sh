#!/usr/bin/env bash
# Install Nix for this user, then apply the dotfiles flake.
# Usage: setup-nix.sh [--nix-only]
set -euo pipefail

FLAKE="${NIX_FLAKE:-$(cd "$(dirname "$0")/.." && pwd)}"
WITH_HOME=1
[ "${1:-}" = "--nix-only" ] && WITH_HOME=0

if [ -e /etc/NIXOS ]; then
  echo "This is NixOS. Use: sudo nixos-rebuild switch --flake $FLAKE#private-daedalus-host" >&2
  exit 0
fi

case "$(uname -s):$(uname -m)" in
  Linux:x86_64) HOST=private-daedalus-host ;;
  *)
    echo "Unsupported system: $(uname -s) $(uname -m); this config supports x86_64-linux only." >&2
    exit 1
    ;;
esac

if command -v nix >/dev/null 2>&1; then
  echo "Nix is already installed: $(nix --version)"
else
  # Install only the deps the installer needs, using whichever package manager exists.
  missing=()
  for cmd in curl xz tar bzip2 gzip; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
  done
  if [ "${#missing[@]}" -gt 0 ]; then
    echo "Installing prerequisites: ${missing[*]}"
    if command -v apt-get >/dev/null 2>&1; then
      sudo apt-get update && sudo apt-get install -y curl xz-utils bzip2 gzip tar git
    elif command -v dnf >/dev/null 2>&1; then
      sudo dnf install -y curl xz bzip2 gzip tar git
    elif command -v yum >/dev/null 2>&1; then
      sudo yum install -y curl xz bzip2 gzip tar git
    elif command -v pacman >/dev/null 2>&1; then
      sudo pacman -S --noconfirm curl xz bzip2 gzip tar git
    elif command -v zypper >/dev/null 2>&1; then
      sudo zypper --non-interactive install curl xz bzip2 gzip tar git
    elif command -v apk >/dev/null 2>&1; then
      sudo apk add curl xz bzip2 gzip tar git
    elif command -v brew >/dev/null 2>&1; then
      brew install curl xz bzip2 git
    else
      echo "No known package manager. Install curl, xz, tar, bzip2 and gzip, then rerun." >&2
      exit 1
    fi
  fi

  echo "Installing Nix in single-user mode (no daemon)..."
  INSTALLER=$(mktemp)
  trap 'rm -f "$INSTALLER"' EXIT
  # Versioned URL: the bytes are stable, unlike /nix/install.
  curl -fL https://releases.nixos.org/nix/nix-2.36.0/install -o "$INSTALLER"
  expected=8388dfd4d3c3a0c2dc79f764d453eafcc244255f47c93c1958f4775af22f0353
  actual=$(sha256sum "$INSTALLER" | cut -d' ' -f1)
  if [ "$actual" != "$expected" ]; then
    echo "Nix installer hash changed: $actual. Update the pin in this script." >&2
    exit 1
  fi
  sh "$INSTALLER" --no-daemon
  rm -f "$INSTALLER"
fi

export PATH="$HOME/.nix-profile/bin:$PATH"

mkdir -p "$HOME/.config/nix"
CONF="$HOME/.config/nix/nix.conf"
if grep -q '^experimental-features' "$CONF" 2>/dev/null; then
  # Existing line: append flakes to it instead of duplicating the key.
  # Skip a store symlink (sed -i would replace the link, not edit through it).
  if [ ! -L "$CONF" ] && ! grep -q 'flakes' "$CONF"; then
    sed -i 's/^experimental-features.*/& flakes/' "$CONF"
  fi
else
  printf 'experimental-features = nix-command flakes\n' >> "$CONF"
fi

# New shells pick up the profile; this shell gets the PATH export above.
# shellcheck disable=SC2016 # $HOME must stay literal in the rc files
LINE='. "$HOME/.nix-profile/etc/profile.d/nix.sh"'
for rc in "$HOME/.profile" "$HOME/.bashrc" "$HOME/.zprofile"; do
  [ -f "$rc" ] || continue
  # Home Manager files are read-only symlinks into the store; never write to them.
  if [ -L "$rc" ]; then
    continue
  fi
  grep -Fq "$LINE" "$rc" || printf '\n%s\n' "$LINE" >> "$rc"
done
echo "If your shell does not load ~/.nix-profile, add this line yourself: $LINE"

if [ "$WITH_HOME" -eq 1 ]; then
  echo "Applying Home Manager configuration..."
  # The account name on a new machine need not match the flake's user, so
  # pick the home configuration by host suffix instead of `id -un`.
  KEYS=$(nix eval --raw "$FLAKE#homeConfigurations" --apply 'h: builtins.concatStringsSep "\n" (builtins.attrNames h)')
  KEY=$(printf '%s\n' "$KEYS" | grep "@$HOST\$" | head -n 1 || true)
  if [ -z "$KEY" ]; then
    echo "No home configuration for @$HOST in $FLAKE. Available: $KEYS" >&2
    exit 1
  fi
  nix run "$FLAKE#home-manager" -- switch --flake "$FLAKE#$KEY"
fi

echo "Done. Dev shell: nix develop $FLAKE#default"
