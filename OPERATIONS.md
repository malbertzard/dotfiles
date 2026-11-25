# Operations

Non-obvious tasks for this machine. Config changes go through the flakes; do not
edit generated files in `~/.config` by hand.

## Rust

The toolchain comes from `rust-overlay`, not rustup. Edit
`personal/home/features/development/rust.nix` and rebuild Home Manager:

- `targets` is the `rustup target add` list (wasm, Linux musl, Windows GNU and
  aarch64 by default).
- `extensions` is the `rustup component add` list (`rust-src`, `rustfmt`,
  `clippy`, `llvm-tools-preview`).
- Stable is `cargo`/`rustc`. Nightly is available as `cargo+nightly` and
  `rustc+nightly` so it does not take over the default toolchain.
- Cargo aliases and `net.git-fetch-with-cli` are set through Home Manager's
  `programs.cargo` module in the same file.

## Bootstrap on a new machine

```bash
git clone <this-repo> ~/code/proj/dotfiles
cd ~/code/proj/dotfiles
./scripts/setup-nix.sh          # add --nix-only to skip Home Manager
```

On NixOS, do not run the script's Home Manager step: the host's `nixos-rebuild`
already manages it. Use `sudo nixos-rebuild switch --flake .#private-prometheus-host`; the script
detects NixOS and exits with that message.

The script detects the package manager (`apt`, `dnf`, `yum`, `pacman`, `zypper`,
`apk`, `brew`) and installs the few tools the Nix installer needs. It then
installs Nix in single-user mode, enables `nix-command flakes`, adds the Nix
profile line to your shell files, and applies the current user's
`<user>@<host>` config (for example `private-orpheus-host`, `private-chaos-host` or `private-hyperion-host`) from this flake. That user needs an entry in
`personal/hosts.nix`. On NixOS it skips installation because Nix is already
there.

Supported architectures: x86_64-linux (full setup), aarch64-linux and
aarch64-darwin (smaller portable toolchain). The pinned nixpkgs no longer
supports x86_64-darwin, so Intel Macs are not supported.

Development shell: `nix develop ~/code/proj/dotfiles#default`. It, the formatter
and the small package outputs are built only for `x86_64-linux`; Home Manager
and NixOS configurations still exist for the aarch64 hosts.

## Multiple accounts and profiles

Home Manager configurations are named `<user>@<hostname>`. The portable hosts
define two accounts; both use the host's profile. Switch between them with:

```bash
home-manager switch --flake ~/code/proj/dotfiles#work@private-orpheus-host
```

Profiles live in `personal/home/profiles/`, are named `<who>-<greek-name>` and
are exported as `legacyPackages.x86_64-linux.homeManagerModules.<name>`:
`private-prometheus`, `private-orpheus`, `private-chaos`, `private-hyperion`,
`work-athena`, `work-metis`, `test-sisyphus`, `test-tantalus` and `test-ixion`.
Each host picks one with the `profile` field in `personal/hosts.nix`; the
generic files in that folder are internal building blocks. To add another
account, add an entry to the host's `accounts` list. On NixOS, also add the
matching OS user in `devices/hosts.nix` with its own hash; do not reuse a password.

These profiles are for one human with two hats, not for two independent OS
users. The secrets input is pinned to `/home/malbertzard/code/proj/dotfiles-secrets`
and that home is mode 700, so another user cannot run `home-manager switch`
from this clone. Root-driven `nixos-rebuild` works because root can read it.
To switch profiles as a second OS user, keep a separate clone and secrets
directory under that user's own home and update the `secrets` input plus all
three lock files; do not loosen the 700 permissions.

## Importing this into another flake

```nix
inputs.dotfiles.url = "path:/home/malbertzard/code/proj/dotfiles";

# In your Home Manager modules:
modules = [ dotfiles.legacyPackages.x86_64-linux.homeManagerModules.work-athena ];
# In your nixpkgs config:
overlays = [ dotfiles.overlays.default ];
```

No `specialArgs` are required. The module defaults to user `malbertzard` and
the current system; override `dotfiles.user`, `dotfiles.arch`,
`dotfiles.hostname` and `dotfiles.gitSigning` in your own config if needed.

## Passwords

Real password hashes live in `../dotfiles-secrets/secrets.nix`, a local flake
input outside this repo. This location is fixed in `personal/flake.nix` and in
all three lock files, so the repo must stay at `~/code/proj/dotfiles`. Without
that file the flakes cannot be evaluated.

On a fresh machine, copy the template, paste both hashes, and lock the file down
so other local users cannot read it:

```bash
cp personal/secrets.example.nix ../dotfiles-secrets/secrets.nix
mkpasswd -m sha-512            # paste the result into that file
chmod 700 ../dotfiles-secrets
chmod 600 ../dotfiles-secrets/secrets.nix
```

| Account | Field in `../dotfiles-secrets/secrets.nix` | Then run |
|---------|--------------------------------|----------|
| `malbertzard` (all hosts) | `userHashedPassword` | `sudo nixos-rebuild switch --flake .#private-prometheus-host` on NixOS, or `home-manager switch --flake .#malbertzard@work-metis-host` on other hosts |
| `root` (Framework laptop) | `rootHashedPassword` | `sudo nixos-rebuild switch --flake .#private-prometheus-host` |
| `root` + user (QEMU guests) | hardcoded throwaway `vmHash` in `devices/hosts.nix` | next VM start; passphrase is `disko` |

Important: `users.mutableUsers = false` (`devices/nixos/features/system/users.nix`).
A local `passwd` change is overwritten on the next rebuild. Always change the
hash in `../dotfiles-secrets/secrets.nix` first, then run `nix flake update
personal/secrets` from the repo root — the flakes lock that file by content hash
and will refuse to evaluate until the lock is refreshed.

Never copy that secrets directory into the repo. Do not reuse these passwords elsewhere.

## Rebuild and update

Always use the root flake.

```bash
sudo nixos-rebuild switch --flake .#private-prometheus-host      # NixOS laptop / VM host
home-manager switch --flake .#malbertzard@work-metis-host  # Home Manager-only host
nix flake check                                # evaluate and build all checks
nix flake update                               # all inputs
nix flake update personal                      # one child, then propagate from root
./scripts/update-overlays.sh                   # pull newest overlays into all three locks
```

All CLI packages live in `personal/home/features/cli/tools.nix`, imported by
the `minimal` flavor, so every setup (including `development` and
`workstation`) gets them: core tools, Nix helpers (`nix-search`, `nix-locate`
from `nix-index`, `nix-diff`, `nix-tree`, `nom`, `nix-fast-build`, `deadnix`,
`statix`, `nix-update`), Rust replacements (`fd`, `bat`, `eza`, `zoxide`, `duf`,
`tealdeer`) and the `yazi` file manager. Run `nix-index` once before using
`nix-locate`. `~/.bashrc` aliases `ls`/`ll`/`la` to `eza`, `cat` to `bat`,
`df` to `duf`, and initialises `zoxide` (`z`). Git diffs use `delta` through
the `programs.delta` module.

Builds stay on the overlay commits recorded in `flake.lock`. Run
`scripts/update-overlays.sh` only when you want to move them; it updates
`emacs-overlay` and `rust-overlay` in the root, personal and device locks in one
go. Other inputs are left alone.

Check a system build without switching first when changing a desktop or boot
option: `sudo nixos-rebuild build --flake .#private-prometheus-host`.

## Hyprland session

- System wiring: `devices/nixos/flavors/hyprland/default.nix` (compositor,
  lock, idle, SDDM).
- User config: `personal/config/hypr/` — `hyprland.lua` (keys, keyboard,
  gaps), `hyprlock.conf` (fingerprint unlock), `hypridle.conf` (lock on idle
  and before sleep).
- Edit the files in the repo, then rebuild Home Manager. Reload live with
  `hyprctl reload` or `SUPER + R`.
- The German keyboard layout now lives in `hyprland.lua`
  (`input.kb_layout = "de"`), not in the system locale module.
- Mixed DPI: `hyprland.lua` sets `eDP-1` (laptop) to scale 1 and uses a fallback
  rule of scale 2 for any external display. Change those numbers if you plug in
  a non-HiDPI monitor. `SUPER + Left/Right` moves focus and windows across
  monitors, so workspaces stay global across screens.
- For a TV or a monitor you only plug in sometimes, run `nwg-displays`. Arrange
  the outputs and press Apply: it applies the layout immediately and saves
  `~/.config/hypr/monitors.lua` and `workspaces.lua`, which `hyprland.lua`
  loads on every start (the `require` calls are guarded so a fresh install
  still boots). The saved layout is therefore permanent until you change it in
  the GUI again; it lives in your home, not in this repo.
- `SUPER + P` makes the active window float and pin it, so it stays visible on
  every workspace (for example Firefox on two screens). Press it again on that
  window to unpin and tile it again.
- `SUPER + Return` opens WezTerm. Its full config is generated from Nix in
  `personal/home/features/application/terminal/wezterm.nix` (simple settings as Nix
  attributes, keybindings as Lua in `extraConfig`). `yazi` is configured in the
  shared `tools.nix`; `zathura` is enabled in `desktop-minimal`.
- The desktop stack is stable C/C++ tools: `waybar` (bar, config in
  `personal/config/hypr/waybar/`), `hyprpaper` (wallpaper from
  `personal/config/hypr/wallpaper.png`), `pavucontrol` (audio mixer),
  `nm-applet` (network) and a polkit GNOME agent. Screenshots use `hyprshot`.
  They start from `hyprland.start` in `hyprland.lua`; edit the config files
  there and reload with `SUPER + R`. Replace the PNG in the repo to change the
  wallpaper.
- Lock with `SUPER + L`. Fingerprint needs `fprintd` (enabled by the framework
  hardware flavor) and a real enroll: `fprintd-enroll`.
- If SDDM offers several sessions, pick `Hyprland`. If the session will not
  start, check `journalctl --user -u hyprland` and that
  `~/.config/hypr/hyprland.lua` exists.
- Suspend is handled by logind after 30 min (`power.nix`); hypridle locks after
  1 hour and blanks the panel after 10 min only in the `power-saver` or
  `balanced` profile (never in `performance`). Do not add a second suspend timer.
- `SUPER + B` opens Blueman (Bluetooth manager). `SUPER + SHIFT + P` opens a
  wofi menu to set the PPD profile (`power-saver`, `balanced`, `performance`).
  PPD also switches automatically on battery/AC via its battery-aware mode.

## DisplayLink dock

The dock still needs the evdi module, the `dlm` service and the udev rules in
`devices/nixos/features/hardware/displaylink.nix`. The nixpkgs driver is
EULA-gated: accept the license once, place `displaylink-630.zip` in
`/home/malbertzard/code/proj/dotfiles-files/`. The overlay in
`personal/overlays/pkgs.nix` reads it with a `file://` fixed-output fetch, so no
flake input or repeated prefetch is needed and CI can evaluate without the file.
The archive must keep the pinned hash; replacing it with a different file fails
the fetch. There is no X11
`videoDrivers` list any more. USB autosuspend is now globally enabled again;
the dock-specific udev rules keep the AMD xHCI, Cypress hubs and DisplayLink
endpoints awake. Test with the dock attached after a kernel or desktop change.

Power tuning lives in `devices/nixos/features/hardware/power.nix`: zswap (zstd,
20% pool), `vm.swappiness = 10`, PPD battery-aware switching, and no TLP or
powertop auto-tune. Bluetooth powers down at boot (`bluetooth.nix`) until
Blueman or a device enables it. Docker and CUPS are intentionally left on.

## Framework live ISO

The `framework-hermes-live` ISO boots into Hyprland as `malbertzard`; the throwaway
password is `disko` if autologin fails. It uses the real host's
`private-prometheus` Home Manager profile but none of the LUKS/disko layout,
and is excluded from CI checks.

To build the ISO and export it into a mounted Ventoy folder:

```bash
./scripts/update-ventoy-iso.sh --dir /run/media/malbertzard/Ventoy
```

The script replaces only `<host>.iso` in that folder and prints the ISOs now
available there. Use `--host NAME` or `VENTOY_HOST` to build a different host.
Preparing the Ventoy drive itself is a one-off task and is not kept in this
repo.

## QEMU guest (disko + LUKS + impermanence)

```bash
nix run -L '.#nixosConfigurations.test-tantalus-vm.config.system.build.vmWithDisko'
```

- Unlock both `cryptsystem` and `crypthome` with passphrase `disko`.
- Disk state lives in `./.nixos-vm/<hostname>/`; delete that directory to reset.
- Hibernate smoke test: `touch ~/hiber-marker && sync && systemctl hibernate`,
  reboot the guest, unlock again, and check the marker is still there.

## Hyprland + impermanence VM

For testing desktop changes against disko, dual LUKS and root rollback together:

```bash
nix run -L '.#nixosConfigurations.test-ixion-vm.config.system.build.vmWithDisko'
```

Unlock `cryptsystem` and `crypthome` with `disko`. It boots into the Hyprland
session as `malbertzard`. The qcow lives in `./.nixos-vm/<hostname>/` and survives QEMU
restarts; delete that directory to reset. The root subvolume rolls back on each
cold boot, while `/home` lives in the separate LUKS volume.

## Hyprland test VM

Use this before switching the laptop after a desktop change. It is a throwaway
guest with the same Hyprland session, SDDM autologin and user config, but no
disko, LUKS or persistence:

```bash
nix run -L '.#nixosConfigurations.test-sisyphus-vm.config.system.build.vm'
```

It boots straight into the Hyprland session as `malbertzard` (password `disko`
if autologin fails). The guest state is not saved; quit QEMU to discard it.
Edit `personal/config/hypr/`, run `nix flake check`, then start the VM again.
For the encrypted/impermanence guest use the `test-ixion-vm` command above; `test-tantalus-vm` is the headless variant.

## OpenCode

`opencode` (CLI) and `opencode-desktop` (GUI) are installed by the `ai` flavor
from nixpkgs. Run `opencode-desktop` after a rebuild; no AppImage download or
`appimage-run` is needed. Its config is generated from
`personal/home/features/application/ai/opencode.nix` into
`~/.config/opencode/opencode.jsonc`.

nixpkgs' launcher passes a broken `${NIXOS_OZONE_WL:+...}` argument to Electron,
which opens a blank window. Our overlay replaces only that launcher, so use the
flake package to get the fixed one:

```bash
nix run .#opencode-desktop          # first run downloads ~1 GB from cache.nixos.org
```

Plain `nix run nixpkgs#opencode-desktop` still has the bug.

- The `@dietrichgebert/ponytail` plugin is enabled there; it supplies the
  ponytail skills and modes. The version is pinned to `@5.3.3` in the Nix file;
  bump it there, not in the generated config.
- The shared skills in `personal/config/agents/skills/` are installed to
  `~/.agents/skills` by the agent-kit feature. OpenCode
  discovers both paths automatically; no `skills` entry is needed.
- The `serena` MCP server points at `~/.local/bin/serena`, a binary installed
  outside this repo. If it is missing on a host, remove that server entry from
  the Nix file rather than editing the generated config.
- To add a plugin, edit the `plugins` list in the Nix file and rebuild Home
  Manager. Config changes are picked up without restarting OpenCode; use
  `/reload` if a change does not appear.
- The whole `opencode.jsonc` is generated. Any change made by `opencode mcp add`
  or by hand is lost on the next rebuild; add it to the Nix file instead.

## VSCodium

`programs.vscodium` replaces VS Code. Extensions are declared in
`personal/home/features/application/editors/vscodium.nix` and come from
`pkgs.vscode-extensions`, so no overlay is needed. Add extensions there and
rebuild Home Manager; do not install them from the marketplace at runtime.

## Impermanence

The root subvolume is reset on every cold boot. Only paths listed in
`devices/nixos/features/system/impermanence-btrfs.nix` survive under
`/persist` (`/var/log`, `/var/lib/nixos`, coredumps, the systemd random seed and
timesync state, NetworkManager connections, `/etc/ssh`, `/etc/machine-id`).
`/nix`, `/home` (separate LUKS) and `/boot` are separate filesystems and also
survive. Do not put data you want to keep anywhere else. Old root snapshots are moved to `@old_roots` and deleted after
30 days.

## Agent kit

`personal/config/agents/` is the source of truth; Home Manager installs it to
`~/.agents/`. Edit the repo copy, not `~/.agents`.
