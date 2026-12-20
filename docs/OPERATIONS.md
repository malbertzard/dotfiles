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
already manages it. Use `sudo nixos-rebuild switch --flake .#private-daedalus-host`; the script
detects NixOS and exits with that message.

The script detects the package manager (`apt`, `dnf`, `yum`, `pacman`, `zypper`,
`apk`, `brew`) and installs the few tools the Nix installer needs. It then
installs Nix in single-user mode, enables `nix-command flakes`, adds the Nix
profile line to your shell files, and applies `malbertzard@private-daedalus-host`
from this flake. On NixOS it skips installation because Nix is already there.

Only x86_64-linux is supported now. The pinned nixpkgs no longer supports
x86_64-darwin, so Intel Macs are not supported.

Development shell: `nix develop ~/code/proj/dotfiles#default`. It, the formatter
and the small package outputs are built only for `x86_64-linux`, like every
Home Manager and NixOS configuration now.

## Accounts and profiles

Home Manager configurations are named `<user>@<hostname>`. Each host has one
user account and one profile. Switch to the new session's user config with:

```bash
home-manager switch --flake ~/code/proj/dotfiles#malbertzard@private-daedalus-host
```

Profiles live in `personal/home/profiles/`, are named `<who>-<greek-name>` and
are exported as `legacyPackages.x86_64-linux.homeManagerModules.<name>`:
`private-daedalus` (KDE session) and `minimal`. Each host picks one with the
`profile` field in
`personal/hosts.nix`. On NixOS, add the matching OS user in
`devices/hosts.nix` with its own hash; do not reuse a password.

Real password hashes are agenix secrets in `devices/secrets/*.age`,
encrypted to the host SSH public key (`devices/ssh/ssh_host_ed25519_key.pub`)
and decrypted at activation with `/etc/ssh/ssh_host_ed25519_key` (persisted
via impermanence). See "Passwords" below.

## Importing this into another flake

```nix
inputs.dotfiles.url = "path:/home/malbertzard/code/proj/dotfiles";

# In your Home Manager modules:
modules = [ dotfiles.legacyPackages.x86_64-linux.homeManagerModules.private-daedalus ];
# In your nixpkgs config:
overlays = [ dotfiles.overlays.default ];
```

No `specialArgs` are required. The module defaults to user `malbertzard` and
the current system; override `dotfiles.user`, `dotfiles.arch`,
`dotfiles.hostname` and `dotfiles.gitSigning` in your own config if needed.

## Passwords

Real password hashes are agenix secrets (`devices/secrets/password-*.age`,
plus `borg-passphrase.age` and `ssh-id-ed25519.age`), encrypted to the host
SSH public key in `devices/ssh/` and decrypted at activation with the
private host key at `/etc/ssh/ssh_host_ed25519_key` (persisted via
impermanence, so it survives rollback). Only the real host imports
`secrets.nix`; guests/ISOs keep the throwaway inline `vmHash`.

Changing a password — generate a fresh hash and re-encrypt it (the
recipients are the committed host pubkey converted with `ssh-to-age`;
`nix run github:ryantm/agenix -- -e <file>` also works interactively):

```bash
mkpasswd -m sha-512 | age -R <(ssh-to-age -i devices/ssh/ssh_host_ed25519_key.pub) \
  -o devices/secrets/password-malbertzard.age
git add devices/secrets/password-malbertzard.age
sudo nixos-rebuild switch --flake .#private-daedalus-host
```

| Account | Secret in `devices/secrets/` | Then run |
|---------|-------------------------------|----------|
| `malbertzard` (real host) | `password-malbertzard.age` | `sudo nixos-rebuild switch --flake .#private-daedalus-host` |
| `root` (Framework laptop) | `password-root.age` | `sudo nixos-rebuild switch --flake .#private-daedalus-host` |
| `root` + user (QEMU guests / ISOs) | hardcoded throwaway `vmHash` in `devices/hosts.nix` | next VM/ISO boot; passphrase is `disko` |

Important: `users.mutableUsers = false` (`devices/nixos/features/system/users.nix`).
A local `passwd` change is overwritten on the next rebuild and does not
update the secret. Re-encrypt instead. Do not reuse these passwords elsewhere.

The private host key is the master key for all secrets: keep one offline
backup (in addition to the installed `/persist/etc/ssh/` copy). Losing it
means resetting passwords from a live ISO (`nixos-enter`, `passwd`) and
re-encrypting fresh secrets to a new host key.

For fresh installs the key also lives in the repo as a passphrase blob
(`devices/ssh/ssh-host-key.age`, age scrypt): `scripts/install-fresh.sh`
prompts for the passphrase on the console and decrypts it before wiping
anything, so no separate key media is needed. Create/rotate it with
`age -p -o devices/ssh/ssh-host-key.age /etc/ssh/ssh_host_ed25519_key`
(needs read access to the key; the blob is safe to commit — its security
is the passphrase's strength, so use a long one). The offline backup
above still applies: losing both key and passphrase loses the secrets.

## Rebuild and update

Always use the root flake.

```bash
sudo nixos-rebuild switch --flake .#private-daedalus-host    # KDE session
home-manager switch --flake .#malbertzard@private-daedalus-host
nix flake check                                # evaluate and build all checks (incl. rollback test, nixfmt, shellcheck)
nix build .#checks.x86_64-linux.shellcheck-scripts .#checks.x86_64-linux.install-fresh-guardrails   # fast subset only
git config core.hooksPath .githooks            # once per clone: pre-commit formatting + script checks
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

Builds stay on the pinned commits recorded in `flake.lock`. Run
`scripts/update-overlays.sh` only when you want to move them; it updates
`emacs-overlay` and `rust-overlay` in the root, personal and device locks in
one go. Other inputs are left alone.

Check a system build without switching first when changing a desktop or boot
option: `sudo nixos-rebuild build --flake .#private-daedalus-host`.

## KDE session

The real host uses the KDE setup. It is configured with NixOS modules in
`devices/nixos/flavors/kde/default.nix`:

- `services.desktopManager.plasma6.enable = true` installs Plasma.
- `services.displayManager.sddm = { enable = true; wayland.enable = true; }`
  and `services.displayManager.defaultSession = "plasma"` handle login.
- `environment.variables.KWIN_DRM_PREFER_COLOR_DEPTH = "24"` keeps 24-bit
  colour on the DisplayLink dock.

The Home Manager profile uses `plasma-manager` for declarative KDE settings:
- 5 virtual desktops: `code`, `web`, `notes`, `tools`, `chat`.
- Default terminal is WezTerm; default image viewer is Gwenview; default browser
  is Firefox.
- WezTerm, Firefox, Obsidian and Spotify start on login.
- `overrideConfig` is left off, so settings made in System Settings still win.

- Pick `plasma` in SDDM if it offers several sessions. If the session will not
  start, check `journalctl -u sddm` and `journalctl --user`.
- Keyboard layout and monitor layout are set in KDE's display settings, not in
  the system locale module.
- WezTerm is configured from Nix in
  `personal/home/features/application/terminal/wezterm.nix` (simple settings as
  Nix attributes, keybindings as Lua in `extraConfig`). `yazi` is configured in
  the shared `tools.nix`; `zathura` is enabled in `desktop-minimal`.
- Screenshots use Spectacle from Plasma. Lock with `SUPER + L`; fingerprint
  needs `fprintd` (enabled by the framework hardware flavor) and a real enroll:
  `fprintd-enroll`.
- Suspend is handled by logind after 30 min (`power.nix`). Do not add a second
  suspend timer.
- PPD switches automatically on battery/AC. To set it manually, run
  `powerprofilesctl set balanced` (or `power-saver` / `performance`).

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

## Live ISOs

`framework-daedalus-live` is the only live ISO. It shares the Framework
hardware setup with the real host but uses the throwaway password `disko` if
autologin fails and does not use the real disk layout. Its toplevel is a
flake check (`nixos-framework-daedalus-live`, also built by CI); only the
ISO image itself is built on demand by `update-ventoy-iso.sh` below.

To build an ISO and export it into a mounted Ventoy folder:

```bash
./scripts/update-ventoy-iso.sh --dir /run/media/malbertzard/Ventoy
./scripts/update-ventoy-iso.sh --dir /run/media/malbertzard/Ventoy --host framework-daedalus-live
```

The script replaces only `<host>.iso` in that folder and prints the ISOs now
available there. `VENTOY_HOST` is an alternative to `--host`. Preparing the
Ventoy drive itself is a one-off task and is not kept in this repo.

## Minimal VM (disko + LUKS + impermanence)

`test-momus-vm` is the minimal VM guest for the disko layout the real host
now uses. The `impermanence-vm` flavor gives it a GPT with dual LUKS, btrfs
root rollback (shared `impermanence-btrfs.nix`) and a persistent qcow, so it
is the rollback test guest for `private-daedalus-host` (hibernate cannot be
tested in this harness, see below):

```bash
nix run -L '.#nixosConfigurations.test-momus-vm.config.system.build.vmWithDisko'
```

- Unlock `cryptsystem` and `crypthome` with passphrase `disko`.
- Disk state lives in `./.nixos-vm/<hostname>/`; delete that directory to reset.
  Stop any running guest before re-running `nix run ...vmWithDisko`: if the
  wrapper reports it is recreating `main.qcow2` (backing image gone), guest
  state was reset — make sure no other QEMU instance holds the disk first.
- Hibernate cannot be tested in this harness (verified 2026-12-17): the
  kernel freeze fails with `-95` at the virtio-fs device (`virtio-fs:
  suspend/resume not yet supported` in the guest kernel log), because the
  qemu-vm run script attaches virtio-fs shares the guest initrd needs, so
  the guest hangs. Do not kill QEMU to escape — that corrupts the guest
  btrfs. Test hibernate on real hardware instead (Phase 9); the resume
  wiring itself (`resume=/dev/sysvg/swap`, `systemd-hibernate-resume.service`
  finding the device in initrd) does run in the guest.

## KDE test VM

`private-daedalus-vm` is a throwaway GUI guest for testing desktop changes
before switching the laptop. It has no disko, LUKS or persistence:

```bash
nix run -L '.#nixosConfigurations.private-daedalus-vm.config.system.build.vm'
```

Run that from a temporary directory: the VM writes `<hostname>.qcow2` into the
current folder and `.gitignore` hides it. Remove the file when done.

It boots straight into the new KDE session as `malbertzard` (password `disko`
if autologin fails). Guest state is not saved; quit QEMU to discard it. Edit
the profiles in `personal/home/profiles/`, run `nix flake check`, then start
the VM again.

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
- The `serena` MCP server goes through a small `serena-mcp` wrapper that
  execs `~/.local/bin/serena` (installed outside this repo) when present and
  fails fast when it is not — the check is at runtime, so builds from other
  machines stay correct.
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
timesync state, NetworkManager connections and state, `/etc/ssh`,
`/etc/machine-id`, bluetooth pairings, fingerprint enrollments, CUPS,
colord, AccountsService, sddm, fwupd and
power-profiles-daemon state). Docker is rootless, so its data lives in
`~/.local/share/docker` under `/home` (separate LUKS, survives anyway);
libvirt is not enabled. Caches are deliberately not persisted.

If the initrd rollback fails, boot stops at the emergency shell (a plain
root shell by design — stock sulogin is unreachable with the locked-root
setup). From there: `journalctl -b -u rollback` shows the failing step,
`mount /dev/sysvg/root /mnt` + `btrfs check` inspect the filesystem, and
`exit` continues the boot on the old root. The common cause is the mount
itself refusing (`wrong fs type` / exit 32) after filesystem damage —
e.g. repeatedly killing the VM guest mid-boot — in which case repair
offline (`btrfs check --repair` from a rescue system) or, for the
disposable test guest, reset it (`rm -rf .nixos-vm/<hostname>`).
`/nix`, `/home` (separate LUKS) and `/boot` are separate filesystems and also
survive. Do not put data you want to keep anywhere else. Old root snapshots are moved to `@old_roots` and deleted after
30 days.

## Disk unlock (TPM2) and TRIM

Two LUKS volumes (`cryptsystem`, `crypthome`; layout in
`devices/nixos/lib/disko-layout.nix`) each ask for a passphrase at boot —
two prompts on a daily-driver laptop. The real host narrows this to one
without giving up the separate-key property:

- **cryptsystem: TPM2 slot** (declared in
  `devices/hosts/private-daedalus-host/configuration.nix` as
  `tpm2-device=auto`). Until a token is enrolled this is a no-op and
  boot asks for the passphrase as before.
- **crypthome: passphrase only, forever.** `/home` (documents, SSH key,
  borg passphrase) stays behind its own prompt.

Enroll once, on the installed system:

```bash
ls /dev/tpmrm0    # Framework fTPM; enable in BIOS setup if missing
sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 /dev/disk/by-partlabel/luks-system
# asks for the current passphrase; leave the optional TPM PIN empty
# for transparent unlock at boot
sudo systemd-cryptenroll /dev/disk/by-partlabel/luks-system   # list tokens
```

PCR 7 binds the unlock to the Secure Boot state only, so kernel,
initrd, and bootloader updates do not re-lock the disk (other PCR sets
do). Then reboot: cryptsystem unlocks silently, crypthome asks once;
hibernate/resume behaves the same. Keep the passphrase slot as
fallback — never remove it. If a firmware change ever moves PCR 7,
boot simply asks for the cryptsystem passphrase again; type it and
re-enroll afterwards if wanted.

Threat model, plainly: the TPM slot protects a stolen or removed disk
(the token is sealed to this machine's TPM). It does **not** protect
against someone booting this laptop — the TPM will unlock cryptsystem
for them up to the login prompt, and if the boot rollback fails, to a
root shell at the initrd emergency prompt (the rollback unit runs after
cryptsystem unlock; see the Impermanence section). That is why crypthome
gets no token: the data that matters stays behind the second passphrase
either way.
(The reverse split, TPM on crypthome only, was rejected for exactly
that reason.) FIDO2 is the same idea with a touch instead of a chip —
`systemd-cryptenroll --fido2-device=auto /dev/disk/by-partlabel/luks-system`,
plus `fido2-device=auto` next to `tpm2-device=auto` in the config.

TRIM: both LUKS volumes keep `allowDiscards = true`. Discard requests
cannot pass dm-crypt without it, so dropping it would silently turn
every trim into a no-op; the accepted cost is that the NVMe controller
sees allocation patterns (never plaintext). No btrfs mount uses the
`discard` option — continuous synchronous discards add churn and
latency on heavy deletes. Instead `devices/nixos/features/system/fstrim.nix`
(imported by the `minimal` flavor) enables the weekly `fstrim.timer`:

```bash
systemctl list-timers fstrim.timer   # next weekly run
sudo fstrim -av                      # trim now, all mounted filesystems
```

## Fresh install on the Framework (disko)

Full tick-the-box walkthrough (VM test → ISO → install → borg restore):
`docs/MIGRATION.md`.

The real host config already describes the target disk
(`disko-framework.nix`, by-id device for the SN770); do **not**
`nixos-rebuild switch` into it from the running ext4 system — its mounts do
not exist yet. Install from the live ISO instead:

```bash
# Before wiping anything: confirm the pre-migration borg archive (below).
# Needed on separate media: only this repo (clone/copy; the encrypted host
# key blob is in it) plus, optionally, displaylink-630.zip for the dock
# driver — without the zip the install disables DisplayLink and you flip
# it back in devices/hosts.nix + rebuild later.
./scripts/update-ventoy-iso.sh --dir /run/media/malbertzard/Ventoy

# Boot the ISO (any NixOS ISO works — ours also ships the script as
# `install-fresh`), get a root shell, clone/copy the repo, then one command:
sudo ~/code/proj/dotfiles/scripts/install-fresh.sh
# The script verifies the disk serial, prompts for the host-key blob
# passphrase, trial-decrypts all secrets, runs the flake's pinned
# diskoScript (prompts for the LUKS passphrase), places host key + repo
# (+ DisplayLink zip if staged) into the target, runs nixos-install and
# checks the boot entries. All checks run before the WIPE prompt.
reboot   # remove the USB first; unlock cryptsystem + crypthome at boot
```

Alternative runner: `nixos-anywhere --flake .#private-daedalus-host
--extra-files <bundle> <user@target>` (needs SSH on the live system and
the DisplayLink zip staged on the runner itself). The script above is
the local default — no SSH needed. (Tried 2026-12-17: `--vm-test` against
`test-momus-vm` currently dies in the upstream test driver's shellcheck
stage — SC2030/SC2031 info warnings on the generated disko script, not a
layout problem. Our script runs the same generated `diskoScript`
directly, bypassing that check.)

After first boot (ideally from a console, before logging in), browse the
pre-migration borg archive and copy over only the files you want to keep
(see below and MIGRATION.md Phase 8 — not a wholesale restore). There is no
recurring borg job to start afterwards. Test a cold reboot (root marker
gone, `/persist` + `/home` markers survive) and hibernate once.

## Borg backup

One-off only: borg was used **once** for the migration (archive
`pre-migration-2026-12-11`), there is no recurring borg job or timer.
`devices/nixos/features/system/borg-backup.nix` (imported only by the real
host) therefore declares just the mounts plus the `borgbackup` package for
manual browsing during the migration; delete that import (and the archive)
once the cherry-picking is done. The repository lives in `borg-store.img`
(ext4, 150 GiB) on the external NTFS drive `Externe`: the drive is mounted
at `/run/media/malbertzard/Externe` by UUID, the image loop-mounted at
`/mnt/borg-store`, repo at `/mnt/borg-store/repo` (borg cannot use NTFS
directly). Both mounts are `nofail` — with the drive unplugged, nothing
happens until you plug it in and mount manually.

- The exported borg repokey backup (`borg.key`, kept outside the repo
  alongside the host key) is only needed if the repo `config` is lost
  (`BORG_KEY_FILE=...`); the passphrase alone unlocks the existing repo.
  Keep copies of both files off-laptop.
- Pre-migration state (verified 2026-12-12): repo created ad-hoc
  2026-12-11, single archive `pre-migration-2026-12-11`
  (`/home/malbertzard`, 83.79 GB, excludes `.cache`, `.nix-profile`, Trash,
  `.nixos-vm`, plus a staged `etc-staging/machine-id`). `borg info`, sample
  extracts (hashes matched live files) and `borg check --repository-only`
  all pass. On the old system use `nix shell nixpkgs#borgbackup -c borg …`
  (borg is not installed there); the new host has it in `systemPackages`.

Browse the archive and copy selectively — do not restore it wholesale
(the migration is partly a declutter, see `docs/MIGRATION.md` Phase 8). As
root so owners are preserved:

```bash
# On a system where Externe is not yet mounted (e.g. live ISO):
losetup -f --show /run/media/malbertzard/Externe/borg-store.img # note /dev/loopN
mount /dev/loopN /mnt/borg-store
export BORG_PASSPHRASE="$(cat /run/agenix/borg-passphrase)"   # on the new system (old system: ~/code/proj/dotfiles-secrets/borg-passphrase)
export BORG_RELOCATED_REPO_ACCESS_IS_OK=yes
borg mount /mnt/borg-store/repo::pre-migration-2026-12-11 /mnt/borg-archive
ls /mnt/borg-archive/home/malbertzard          # browse, then copy only what matters:
rsync -a /mnt/borg-archive/home/malbertzard/.ssh /home/malbertzard/
borg umount /mnt/borg-archive
# Or extract individual paths without mounting (cwd-relative, hence cd /):
# cd / && borg extract --strip-components 0 /mnt/borg-store/repo::pre-migration-2026-12-11 \
#   home/malbertzard/.ssh
# Machine-id staged in the archive, for /persist/etc/machine-id after install:
sudo BORG_PASSPHRASE="$(cat /run/agenix/borg-passphrase)" \
  borg extract --stdout /mnt/borg-store/repo::pre-migration-2026-12-11 \
  tmp/opencode/borgimg/etc-staging/machine-id | sudo tee /persist/etc/machine-id
```

## Agent kit

`personal/config/agents/` is the source of truth; Home Manager installs it to
`~/.agents/`. Edit the repo copy, not `~/.agents`.

## OpenConnect

The NetworkManager plugin provides GUI integration, but its helper runs as the
`nm-openconnect` user. Use system-wide connections in the NetworkManager GUI for
that path. Private (per-user) profiles are not readable by that helper, so use
the installed CLI instead:

```bash
ocp vpn.example.com
```
