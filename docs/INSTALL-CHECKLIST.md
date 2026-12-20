# Install checklist — new host (private-daedalus-host)

Short tick-box version of [MIGRATION.md](MIGRATION.md). Same steps, less text.
Work top to bottom. Tick each box as you go.

- 💻 = old laptop (current system) · 💿 = live USB (Ventoy stick) · 🔧 = new system
- 🛑 **STOP** = do not continue until fixed. Steps before the wipe are cheap; after it they are not.

**You need:** power cable plugged in · Ventoy stick with the ISO · network
in the live system (Step 4) · `Externe` drive (borg, Steps 1+7) · the
host-key passphrase from Step 1 · a pen for the new LUKS passphrase (Step 6).
Optional: a USB stick with `displaylink-630.zip` if the dock must work
immediately (Step 2) — without it, the install simply skips the dock driver.

Passwords in this checklist:

| What | Password |
|---|---|
| Live ISO login + `sudo` | `disko` |
| VM guest LUKS + login | `disko` |
| New disk LUKS (both volumes) | **you choose in Step 6 — write it down** |
| New system login + `sudo` | your old passwords (from agenix secrets) |

---

## Step 1 — 💻 On the old laptop: prove nothing is lost

- [ ] Power cable plugged in, `Externe` plugged in.
- [ ] Repo is clean and safe on GitHub:

  ```bash
  cd ~/code/proj/dotfiles && git status --short && git log --oneline -1
  ```

  Expect: no output from `git status`, HEAD `229d480` or newer. (Already pushed.)

- [ ] 🛑 **Key check:** the private host key really opens the secrets in the repo
  (this key is the master key for all passwords on the new system):

  ```bash
  sudo age -d -i /etc/ssh/ssh_host_ed25519_key devices/secrets/password-malbertzard.age | head -c 20; echo
  sudo age -d -i /etc/ssh/ssh_host_ed25519_key devices/secrets/password-malbertzard.age > /tmp/pw.txt && cmp /tmp/pw.txt ~/code/proj/dotfiles-secrets/malbertzard.hash && echo KEY-OK && rm /tmp/pw.txt
  ```

  Expect: `KEY-OK`. 🛑 If not: stop. Without this key the new system gets no working passwords.

- [ ] 🛑 **Borg check:** open the one-time archive once and look at it:

  ```bash
  IMG=/run/media/malbertzard/Externe/borg-store.img
  sudo install -d /mnt/borg-audit && LOOP=$(sudo losetup -f --show "$IMG") && sudo mount "$LOOP" /mnt/borg-audit
  export BORG_PASSPHRASE="$(cat ~/code/proj/dotfiles-secrets/borg-passphrase)"
  nix shell nixpkgs#borgbackup -c borg list /mnt/borg-audit/repo
  sudo umount /mnt/borg-audit && sudo losetup -d "$LOOP" && unset BORG_PASSPHRASE
  ```

  Expect: exactly one archive, `pre-migration-2026-12-11`. 🛑 If not: stop.

- [ ] Only if you need Docker/libvirt data that borg does not have — snapshot it:

  ```bash
  EXT=/run/media/malbertzard/Externe/pre-migration-rootfs-2026-12
  sudo rsync -a /persist/ "$EXT/persist/"
  sudo rsync -a /var/lib/docker/ "$EXT/var-lib-docker/"   # only if the dir exists
  ```

**Done when:** `KEY-OK` printed, borg archive listed, repo clean.

---

## Step 2 — 💻 Old laptop: optional DisplayLink zip stick

No kit stick needed anymore: the private host key is in the repo as a
passphrase blob (`devices/ssh/ssh-host-key.age`), and the repo itself
comes from GitHub in Step 5. A stick is only useful for the dock driver zip.

- [ ] Skip this step if you don't need the dock on day one (install works without it; add zip + rebuild later).
- [ ] Otherwise plug in a stick, find its name (`ls /run/media/malbertzard/`), then:

  ```bash
  STICK=/run/media/malbertzard/<stick-name>
  install -d "$STICK/dotfiles-files" && cp -a ~/code/proj/dotfiles-files/displaylink-630.zip "$STICK/dotfiles-files/"
  ls "$STICK/dotfiles-files"
  ```

  Expect: `displaylink-630.zip`

- [ ] Note the SSH fingerprint for the Step-7 comparison (photo is fine):

  ```bash
  ssh-keygen -lf ~/.ssh/id_ed25519.pub
  ```

- [ ] Unplug `Externe` again (it stays off until Step 7).

**Done when:** zip on the stick (or consciously skipped) · fingerprint noted.

---

## Step 3 — 🧪 Optional but recommended: 5-minute VM test

Skip only if you already did it this week.

- [ ] Start the test guest and unlock both volumes with `disko`:

  ```bash
  cd ~/code/proj/dotfiles
  nix run -L '.#nixosConfigurations.test-momus-vm.config.system.build.vmWithDisko'
  ```

- [ ] Inside the guest (login `malbertzard` / `disko`):

  ```bash
  touch ~/persist-marker && sudo touch /root-marker && sync && sudo reboot
  ```

  Unlock again. Expect: `~/persist-marker` still there, `/root-marker` gone.
  🛑 If not: stop here and fix — do not test on the real disk.

- [ ] Shut the guest down with `poweroff` inside the guest (never kill the QEMU window).
- [ ] Hibernate is **not** tested here — it cannot work in this VM. It is Step 8.

---

## Step 4 — 💿 Live USB: boot and check the disk

- [ ] Only the Ventoy stick (plus the optional zip stick from Step 2) plugged in. Everything else out (also `Externe`).
- [ ] Power on → boot menu key **F12** → boot the USB stick.
- [ ] Log in as `malbertzard` / `disko`, open a terminal, become root: `sudo -i`
- [ ] Network works:

  ```bash
  ping -c1 cache.nixos.org
  ```

  🛑 No network: stop. (`nmcli dev wifi connect <SSID> password <pw>` if you need WLAN.)

- [ ] 🛑 **Disk check — serial must be `24160G800944`:**

  ```bash
  lsblk -d -o NAME,MODEL,SIZE,SERIAL
  readlink -f /dev/disk/by-id/nvme-WD_BLACK_SN770_500GB_24160G800944
  ```

  🛑 Wrong serial or device missing: stop. This is the last free exit.

**Done when:** root shell, network up, serial `24160G800944` confirmed.

---

## Step 5 — 💿 Live USB: get the repo into the live system

- [ ] Clone the repo from GitHub (network already checked in Step 4):

  ```bash
  install -d ~/code/proj
  git clone https://github.com/malbertzard/dotfiles ~/code/proj/dotfiles
  test -f ~/code/proj/dotfiles/flake.nix && echo repo-ok
  ```

  Expect: `repo-ok`. (Offline alternative: copy a repo snapshot from any stick with `cp -a <stick>/dotfiles ~/code/proj/dotfiles/`.)

---

## Step 6 — 💿 Live USB: ⚠️ install (point of no return)

The internal disk gets wiped now. The script checks serial, host key, and
all secrets again before it asks you to type `WIPE`.

- [ ] Decide the new LUKS passphrase now and write it on paper. Same passphrase for both volumes.
- [ ] Run the one command (zip stick, if any, stays plugged in):

  ```bash
  sudo ~/code/proj/dotfiles/scripts/install-fresh.sh
  ```

- [ ] Type the host-key passphrase when age prompts (decrypts `devices/ssh/ssh-host-key.age` from the repo).
- [ ] Type `WIPE` when asked. Then type the new LUKS passphrase twice when disko asks.
- [ ] Wait until the script prints `Done. Remove USB media and reboot.`
      🛑 Any `error:` line: screenshot it, stop, reboot the ISO and re-run — the script is safe to re-run.
- [ ] Pull both USB sticks out, then reboot:

  ```bash
  reboot
  ```

**Done when:** the new system boots to the LUKS prompt.

---

## Step 7 — 🔧 New system: first boot + pick files from borg

Borg is used **once**, here. There is no borg job or timer afterwards.

- [ ] Unlock `cryptsystem`, then `crypthome` (both with the Step-6 passphrase). Log in with your old password.
- [ ] Plug in `Externe`. Mount the two declared mounts:

  ```bash
  mount /run/media/malbertzard/Externe && mount /mnt/borg-store
  ```

- [ ] Open the archive in a terminal (Ctrl+Alt+F3, `sudo -i` if you want root):

  ```bash
  export BORG_PASSPHRASE="$(cat /run/agenix/borg-passphrase)"
  export BORG_RELOCATED_REPO_ACCESS_IS_OK=yes
  install -d /mnt/borg-archive
  borg mount /mnt/borg-store/repo::pre-migration-2026-12-11 /mnt/borg-archive
  du -sh /mnt/borg-archive/home/malbertzard/* 2>/dev/null | sort -h
  ```

- [ ] Look first, copy second. Copy **only** what you want to keep (as root, so owners stay right). Examples:

  ```bash
  SRC=/mnt/borg-archive/home/malbertzard; DST=/home/malbertzard
  rsync -a --progress "$SRC/code/<one-project>" "$DST/code/"
  rsync -a --progress "$SRC/Dokumente/<chosen-file>" "$DST/Dokumente/"
  ```

  Do **not** restore everything — the fresh home is the point. (`~/.ssh` already comes from agenix.)
- [ ] 🛑 Check the SSH fingerprint matches the stick's `ssh-fingerprint.txt` (expected if you copied `~/.ssh`):

  ```bash
  ssh-keygen -y -f ~/.ssh/id_ed25519 | ssh-keygen -lf -
  ```

- [ ] Close borg and reboot:

  ```bash
  borg umount /mnt/borg-archive && sync && reboot
  ```

**Done when:** your chosen files are in the new home, fingerprint matches, archive unmounted unchanged.

---

## Step 8 — 🔧 New system: TPM unlock + device tests

Goal: boot asks for only **one** passphrase (home). The system volume opens via TPM.

- [ ] Enroll the TPM once (keep the passphrase slot as fallback — never remove it):

  ```bash
  ls /dev/tpmrm0
  sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 /dev/disk/by-partlabel/luks-system
  # current passphrase when asked; leave the optional TPM PIN empty
  ```

- [ ] Reboot test: `cryptsystem` should unlock silently, `crypthome` asks once. 🛑 If both ask: type both passphrases, boot works, just re-check enrollment output above.
- [ ] TRIM timer is running:

  ```bash
  systemctl list-timers fstrim.timer
  ```

- [ ] Rollback test (root resets, home survives):

  ```bash
  sudo touch /root-marker && touch ~/home-marker && sudo reboot
  ```

  Expect after reboot: `/root-marker` gone, `~/home-marker` still there.
- [ ] Hibernate test (real hardware only — this is the Step-3 skip):

  ```bash
  touch ~/hiber-marker && sync && systemctl hibernate
  ```

  Power on, unlock. Expect: marker there, same session resumed.
- [ ] Eyes-on checks: dock plug/unplug (DisplayLink), sound, WLAN, `docker ps`.
- [ ] Health checks are clean:

  ```bash
  systemctl --failed
  cd ~/code/proj/dotfiles && nix flake check
  ```

**Done when:** one-prompt boot, markers behave, hibernate works, no failed units.

---

## Step 9 — 🔧 Cleanup (only after Step 8 is green)

- [ ] Wipe any stick that held plaintext secrets (only an old-style kit stick;
  the Step-2 zip stick holds no secrets). The host key itself now lives only
  encrypted in the repo plus the installed copy.
- [ ] Delete the old plaintext secrets folder on the new system once login is proven:
  `~/code/proj/dotfiles-secrets/` (old hashes, borg passphrase, borg key).
  Keep one offline copy of the host key + borg key somewhere safe if you still need borg.
- [ ] Optional: delete the borg archive itself (frees ~37 GiB on `Externe`):

  ```bash
  borg delete /mnt/borg-store/repo::pre-migration-2026-12-11 && borg compact /mnt/borg-store/repo
  ```

- [ ] Optional later: remove the borg mounts/package from
  `devices/nixos/features/system/borg-backup.nix` and rebuild. Not needed for the install.

**Done when:** stick wiped, plaintext secrets gone, migration finished. 🎉

---

## If something goes wrong

| Symptom | Step | Fix |
|---|---|---|
| `KEY-OK` not printed | 1 | Wrong/missing host key. Stop — do not wipe |
| Borg asks about location/TAM | 7 | `export BORG_RELOCATED_REPO_ACCESS_IS_OK=yes`, or confirm once interactively |
| `/mnt/borg-store` empty | 7 | `Externe` not plugged in (mounts are `nofail`) → plug in, `mount /mnt/borg-store` |
| Installer aborts before `WIPE` | 6 | Read the error line (serial/key/secret check). Fix cause, re-run — safe |
| disko: "device busy" | 6 | NVMe still mounted → `mount \| grep nvme` shows it; unmount or reboot the ISO |
| Boots into firmware setup | 6/7 | No boot entry made → re-run Step 6 |
| Login password rejected | 7 | LUKS passphrase (Step 6) ≠ login password (old one, from agenix). Login password still doesn't work → host key missing in target; re-run Step 6 |
| Both LUKS ask after TPM step | 8 | Harmless fallback — type both. Re-check `systemd-cryptenroll` list output |
| Emergency shell at boot | 8 | Rollback failed: `journalctl -b -u rollback` in the shell shows why; `exit` continues boot on old root |
