# Migration: ext4 → disko + Impermanence (Borg nur einmalig)

Einmal-Umzug auf eine neue Plattenaufteilung. Borg ist **kein laufendes
Backup** in diesem Setup: Das Archiv `pre-migration-2026-12-11` wurde
einmal erstellt, wird nach der Installation einmal durchsucht, und kann
danach gelöscht werden. Es gibt bewusst keinen Borg-Job und keinen Timer.

Jede Phase nennt **Was wird gemacht** und **Was wird benötigt**
(Geräte, Dateien, Passwörter, Zeit). **Fertig, wenn** ist der Nachweis,
dass die Phase funktioniert hat. **🛑 Stopp** heißt: erst Fehler klären.

| Kontext | Bedeutung |
|---|---|
| 💻 Aktueller Laptop | Shell als `malbertzard`, `sudo` wo nötig |
| 🧪 VM-Gast | Login `malbertzard` / Passwort `disko` |
| 💿 Live-ISO | Root-Shell (`sudo -i`, Passwort `disko`) |
| 🔧 Neu installiert | Root-Shell, Konsole Ctrl+Alt+F3 |

## Ausgangslage

| | |
|---|---|
| Aktuell | ext4 auf `nvme0n1p2`, Repo-Stand `bbe8618` (+ Borg-Korrektur) |
| Borg (einmalig) | `borg-store.img` auf NTFS-`Externe`, ein Archiv `pre-migration-2026-12-11` (83,79 GB) |
| Zielplatte | SN770 500 GB, Seriennummer `24160G800944` |
| Zielzustand | GPT, Dual-LUKS, LVM+btrfs, Root-Rollback, schlankes frisches Home |
| Bereits erledigt | Commit + `nix flake check` grün, Borg einmalig geprüft, ISO (11 GiB) gebaut **und auf Stick kopiert**, VM-/ISO-Builds im Store |

## Todo-Liste — zum Abhaken

### 💻 Aktueller Laptop
- [x] Repo committet, `nix flake check` grün (Phase 1)
- [x] Borg-Archiv einmalig geöffnet und verifiziert (Phase 1)
- [x] Live-ISO auf Ventoy-Stick kopiert (Phase 3)
- [ ] Falls Docker/VMs wichtig: Rootfs-Snapshot per `sudo rsync` (Phase 1)
- [ ] USB-Kit kopieren: Repo, privater SSH-Host-Key, DisplayLink-Zip, `ssh-fingerprint.txt` (Phase 2)
- [ ] Netzteil einstecken

### 🧪 VM testen
- [ ] `vmWithDisko` starten, LUKS mit `disko` entsperren (Phase 4)
- [ ] Rollback-Test (Marker) bestanden
- [ ] Hibernate-Test bestanden
- [ ] 🛑 Wenn nein: stoppen, Config fixen — Gast per `poweroff` beenden

### 💿 Live-ISO am Framework
- [ ] Nur Ventoy- + Kit-Stick angesteckt, Rest ab (Phase 5)
- [ ] Booten (F12), Login `disko`, Root-Shell, Netz prüfen
- [ ] 🛑 Seriennummer `24160G800944` bestätigt
- [ ] Dateien bereitstellen (Phase 6)
- [ ] ⚠️ disko ausführen, neue LUKS-Passphrase festlegen (Phase 7)
- [ ] Repo + Geheimnisse ins Ziel kopieren, `nixos-install` (Phase 8)
- [ ] Boot-Einträge prüfen, `sync`, `reboot`, Sticks entfernen

### 🔧 Neu installiertes System
- [ ] Entsperren, Login, Root-Konsole (Phase 9)
- [ ] `Externe` mounten, Borg-Archiv **einmal** durchsuchen (`borg mount`)
- [ ] Nur Gewähltes kopieren — kein Voll-Restore
- [ ] Optional: `machine-id`, einzelne Docker-Volumes/Libvirt-Images
- [ ] Prüfen: SSH-Fingerprint stimmt (falls `~/.ssh` kopiert), Home schlank
- [ ] `borg umount`, `reboot`, einloggen
- [ ] Gerätetests: Rollback, Hibernate, Dock/Audio/WLAN/`docker ps` (Phase 10)
- [ ] Kit-Stick wischen, `nix flake check`, `systemctl --failed` leer
- [ ] Archiv erst löschen, wenn Auswahl fertig (`borg delete` + `compact`) — optional

---

## Phase 1 — Sichern & prüfen (Borg, einmalig) 💻

**Was wird gemacht:** Das einmal erstellte Borg-Archiv wird geöffnet und
eine Datei per Hash mit dem Original verglichen. Dazu wird gesichert, was
Borg nicht enthält, und der Repo-Stand wird festgehalten. Am laufenden
System ändert sich nichts.

**Benötigt wird:**
- 💻 Laptop + Netzteil, `Externe` eingesteckt (enthält `borg-store.img`)
- `borg` (auf dem alten System nicht installiert → `nix shell nixpkgs#borgbackup`)
- `~/code/proj/dotfiles-secrets/borg-passphrase`
- Optional: Platz auf `Externe` für den Rootfs-Snapshot

1. Repo-Stand festhalten: `git add -A && git commit …` (falls nötig) und `nix flake check`.
2. 🛑 Borg öffnen, Archiv listen, Hash vergleichen, sauber aushängen:
   ```bash
   IMG=/run/media/malbertzard/Externe/borg-store.img
   sudo install -d /mnt/borg-audit && LOOP=$(sudo losetup -f --show "$IMG") && sudo mount "$LOOP" /mnt/borg-audit
   export BORG_PASSPHRASE="$(cat ~/code/proj/dotfiles-secrets/borg-passphrase)"
   BORG="nix shell nixpkgs#borgbackup -c borg"
   $BORG info /mnt/borg-audit/repo && $BORG list /mnt/borg-audit/repo   # nur pre-migration-2026-12-11
   $BORG extract --stdout /mnt/borg-audit/repo::pre-migration-2026-12-11 home/malbertzard/code/proj/dotfiles/flake.nix | sha256sum
   sha256sum ~/code/proj/dotfiles/flake.nix   # muss übereinstimmen
   sudo umount /mnt/borg-audit && sudo losetup -d "$LOOP" && unset BORG_PASSPHRASE
   ```
3. Nur falls nötig — was Borg nicht enthält, nach `Externe` sichern:
   ```bash
   EXT=/run/media/malbertzard/Externe/pre-migration-rootfs-2026-12
   sudo rsync -a /persist/ "$EXT/persist/"
   sudo rsync -a /var/lib/docker/ "$EXT/var-lib-docker/"   # falls vorhanden
   sudo rsync -a /var/lib/libvirt/ "$EXT/var-lib-libvirt/" # falls vorhanden
   ```

**Fertig, wenn:** ☐ `nix flake check` grün · ☐ Borg-Hash identisch · ☐ Snapshot (falls gebraucht) liegt auf `Externe`.

---

## Phase 2 — USB-Kit vorbereiten 💻

**Was wird gemacht:** Alle Dateien, die der Installer später braucht,
werden auf einen separaten Stick kopiert: Repo, privater SSH-Host-Key
(der Agenix-Masterschlüssel, ohne ihn entschlüsselt das neue System
nichts), DisplayLink-Treiber und der SSH-Fingerprint zum späteren
Vergleich. Passwort-Hashes/Borg-Passphrase/SSH-User-Key liegen dagegen
verschlüsselt im Repo (`devices/secrets/*.age`) und müssen nicht kopiert werden.

**Benötigt wird:**
- 💻 Zweiter USB-Stick (oder Ventoy-Datenpartition), leer genug fürs Repo + 19-MiB-Zip
- `~/code/proj/dotfiles`, `~/code/proj/dotfiles-files`, `/etc/ssh/ssh_host_ed25519_key` (per `sudo` lesbar)

```bash
STICK=/run/media/malbertzard/<STICK-LABEL>
ssh-keygen -lf ~/.ssh/id_ed25519.pub | tee ~/ssh-fingerprint.txt
rsync -a --exclude .nixos-vm ~/code/proj/dotfiles/ "$STICK/dotfiles/"
sudo cp /etc/ssh/ssh_host_ed25519_key "$STICK/ssh_host_ed25519_key" && sudo chmod 600 "$STICK/ssh_host_ed25519_key"
cp -a ~/code/proj/dotfiles-files ~/ssh-fingerprint.txt "$STICK/"
ls "$STICK"   # dotfiles/ ssh_host_ed25519_key dotfiles-files/ ssh-fingerprint.txt
```

**Fertig, wenn:** ☐ Alle Einträge liegen auf dem Stick · ☐ Host-Key nur als Datei `ssh_host_ed25519_key` vorhanden (kein zweites loses Geheimnis).

---

## Phase 3 — Installer-ISO bereitstellen 💻

**Was wird gemacht:** Die Live-ISO wurde bereits gebaut und auf den
Ventoy-Stick kopiert — hier nur noch prüfen, dass sie da ist.

**Benötigt wird:**
- Ventoy-Stick mit ≥ 11 GiB freier Partition (ISO-Datei liegt schon darauf)
- Falls neu zu bauen: `./scripts/update-ventoy-iso.sh --dir /run/media/malbertzard/<VENTOY-LABEL>`

**Fertig, wenn:** ☐ `framework-daedalus-live.iso` auf dem Stick sichtbar (`ls /run/media/malbertzard/Ventoy/`).

---

## Phase 4 — VM testen 🧪

**Was wird gemacht:** Dieselbe Aufteilung (Dual-LUKS, btrfs-Impermanence,
Hibernate) wird in QEMU mit Wegwerf-Platte erprobt: Marker setzen,
Kaltstart (Rollback) und Hibernate auslösen, Marker prüfen.

**Benötigt wird:**
- 🧪 QEMU-Fenster (Image ist bereits gebaut → Start ist sofort da)
- Gast-Passwörter: LUKS `disko`, Login `malbertzard`/`disko`
- Optional Reset: `rm -rf .nixos-vm/test-momus-vm`

1. Starten: `nix run -L '.#nixosConfigurations.test-momus-vm.config.system.build.vmWithDisko'`
2. Rollback: `touch ~/persist-marker && sudo touch /root-marker && sync && sudo reboot`
   → entsperren → `~/persist-marker` da, `/root-marker` **weg**.
3. Hibernate: `touch ~/hiber-marker && sync && systemctl hibernate`
   → neu starten/entsperren → `~/hiber-marker` da.
4. Gast per `poweroff` beenden.

**Fertig, wenn:** ☐ Beide Marker-Tests bestanden.
**🛑 Stopp, wenn:** ein Test fehlschlägt — erst hier fixen, nicht auf der Hardware.

---

## Phase 5 — Live-ISO starten & Platte prüfen 💿

**Was wird gemacht:** Vom Stick booten, Root-Shell öffnen, Netz aufbauen
und die Zielplatte an der Seriennummer zweifelsfrei bestätigen.
**Es wird noch nichts verändert.**

**Benötigt wird:**
- 🔌 Netzteil; nur Ventoy- + Kit-Stick angesteckt (alles andere ab, auch `Externe`)
- 🌐 Netzwerk (LAN bevorzugt; WLAN-Zugangsdaten falls nötig)
- Login `malbertzard`/`disko`, dann `sudo -i`

1. Einschalten → Bootmenü (Framework: F12) → USB/UEFI-Eintrag.
2. Terminal öffnen, Root werden: `sudo -i`
3. Netz: `ip link && nmcli device status && ping -c1 cache.nixos.org`
   (WLAN falls nötig: `nmcli dev wifi connect <SSID> password <pw>`)
4. 🛑 Platte prüfen — Seriennummer muss `24160G800944` sein:
   ```bash
   lsblk -d -o NAME,MODEL,SIZE,SERIAL
   readlink -f /dev/disk/by-id/nvme-WD_BLACK_SN770_500GB_24160G800944
   ```

**Fertig, wenn:** ☐ Root-Shell · ☐ Netz da · ☐ Seriennummer stimmt.
**🛑 Stopp, wenn:** Nummer falsch oder kein Netz.

---

## Phase 6 — Dateien bereitstellen 💿

**Was wird gemacht:** Repo und Treiber-Zip vom Kit-Stick werden ins
Live-System kopiert (Build läuft im Live-System; die Agenix-Geheimnisse
kommen aus dem Repo selbst und brauchen kein Staging — nur der
Host-Key wird in Phase 8 ins Ziel gelegt).

**Benötigt wird:**
- 💿 Kit-Stick aus Phase 2, eingesteckt/gemountet unter `/run/media/malbertzard/<LABEL>`

```bash
STICK=/run/media/malbertzard/<STICK-LABEL>
install -d ~/code/proj
cp -a "$STICK/dotfiles" ~/code/proj/dotfiles
install -d ~/code/proj/dotfiles-files
cp "$STICK/dotfiles-files/displaylink-630.zip" ~/code/proj/dotfiles-files/
ls ~/code/proj/dotfiles-files   # displaylink-630.zip
```

**Fertig, wenn:** ☐ Repo liegt unter `~/code/proj/dotfiles` · ☐ DisplayLink-Zip im Live-Home vorhanden.

---

## Phase 7 — disko: Platte aufteilen 💿 ⚠️ Grenze

> ⚠️ **Punkt ohne Rückkehr:** Die interne Platte wird formatiert. Weiter
> nur mit bestandenem Phase 1 (Borg-Hash) und Phase 5 (Seriennummer).

**Was wird gemacht:** disko löscht die SN770 und erzeugt GPT + ESP,
zwei LUKS-Volumes (`cryptsystem` → LVM/btrfs mit `@root/@nix/@persist`
und 16-GiB-Swap; `crypthome` → `@home`) und mountet alles nach `/mnt`.

**Benötigt wird:**
- 💿 Bestätigte Zielplatte (Phase 5), stromversorgtes Gerät
- 🔑 Neue LUKS-Passphrase — für **beide** Volumes gleich; merken/notieren!

```bash
nix run github:nix-community/disko -- --mode install \
  --flake ~/code/proj/dotfiles#private-daedalus-host
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS
findmnt /mnt /mnt/boot /mnt/home /mnt/persist /mnt/nix
```

**Fertig, wenn:** ☐ Neue Filesysteme unter `/mnt` gemountet.
(Fehler hier? disko einfach erneut laufen lassen — sonst ist nichts passiert.)

---

## Phase 8 — Installieren 💿

**Was wird gemacht:** Das komplette NixOS aus dem Repo wird auf die neue
Platte geschrieben, systemd-boot auf die ESP installiert. Der
SSH-Host-Key wird vor der Installation ins Ziel gelegt (persistiert +
`etc/ssh`-Unterlage), damit Agenix bei der ersten Aktivierung
Passwort-Hashes, SSH-User-Key und Borg-Passphrase entschlüsseln kann.

**Benötigt wird:**
- 💿 Gemountetes Ziel (`/mnt` aus Phase 7)
- 🔑 `ssh_host_ed25519_key` vom Kit-Stick (Phase 2) — der Masterschlüssel

```bash
BUNDLE=/run/media/malbertzard/<STICK-LABEL>
install -d /mnt/home/malbertzard/code/proj
rsync -a --exclude .nixos-vm ~/code/proj/dotfiles/ /mnt/home/malbertzard/code/proj/dotfiles/
install -d -m 700 /mnt/persist/etc/ssh /mnt/etc/ssh
install -m 600 "$BUNDLE/ssh_host_ed25519_key" /mnt/persist/etc/ssh/ssh_host_ed25519_key
install -m 600 "$BUNDLE/ssh_host_ed25519_key" /mnt/etc/ssh/ssh_host_ed25519_key
install -d /mnt/home/malbertzard/code/proj/dotfiles-files
cp "$BUNDLE/dotfiles-files/displaylink-630.zip" /mnt/home/malbertzard/code/proj/dotfiles-files/
nixos-install --root /mnt --flake /mnt/home/malbertzard/code/proj/dotfiles#private-daedalus-host
ls /mnt/boot/loader/entries && ls /mnt/persist/etc/ssh && sync
reboot   # USB-Sticks entfernen
```

**Fertig, wenn:** ☐ Boot-Einträge da · ☐ Host-Key in beiden `etc/ssh`-Orten des Ziels · ☐ System startet neu.

---

## Phase 9 — Erststart & Borg einmalig nutzen 🔧

**Was wird gemacht:** Das neue System bootet allein (Dual-LUKS → Login).
Dann wird das einmalige Borg-Archiv **einmal** eingehängt, durchsucht und
nur Gewähltes ins frische, schlanke Home kopiert. Es läuft danach
**kein** Borg-Job und kein Timer — Borg ist mit dieser Phase erledigt.

**Benötigt wird:**
- 🔧 Neu installiertes System, Konsole als Root (Ctrl+Alt+F3, `sudo -i`)
- 💾 `Externe` mit `borg-store.img` (wird per deklarierter Mounts bereitgestellt)
- 🔑 Borg-Passphrase als Agenix-Secret unter `/run/agenix/borg-passphrase` (nach dem ersten Boot vorhanden)
- Optional: Rootfs-Snapshot von `Externe` (Phase 1) für einzelne Volumes

1. Boot: beide LUKS mit der Phase-7-Passphrase entsperren, Login mit echtem Passwort, Root-Konsole.
2. Mounts aktivieren: `mount /run/media/malbertzard/Externe && mount /mnt/borg-store`
3. Archiv einhängen und sichten (erst schauen, dann kopieren):
   ```bash
   export BORG_PASSPHRASE="$(cat /run/agenix/borg-passphrase)"
   export BORG_RELOCATED_REPO_ACCESS_IS_OK=yes
   install -d /mnt/borg-archive
   borg mount /mnt/borg-store/repo::pre-migration-2026-12-11 /mnt/borg-archive
   du -sh /mnt/borg-archive/home/malbertzard/* /mnt/borg-archive/home/malbertzard/.[!.]* 2>/dev/null | sort -h
   ```
4. Nur Gewähltes kopieren (als Root, Besitzer bleiben erhalten), z. B.:
   ```bash
   SRC=/mnt/borg-archive/home/malbertzard; DST=/home/malbertzard
   rsync -a --progress "$SRC/.ssh" "$DST/"
   rsync -a --progress "$SRC/code/<projekt>" "$DST/code/"
   rsync -a --progress "$SRC/Dokumente/<datei-oder-ordner>" "$DST/Dokumente/"
   borg umount /mnt/borg-archive   # Archiv bleibt unverändert
   ```
   Kandidaten: einzelne Projekte, `Dokumente`/`Bilder`/`Downloads`-Auswahl, `Zotero`, Browser-/Mail-Profile (`~/.ssh` kommt schon aus Agenix). Optional analog: einzelne Docker-Volumes/Libvirt-Images aus dem Snapshot nach `/persist/...` (vor dem Start der Dienste). Optional `machine-id` aus dem Archiv übernehmen statt der frischen.
5. Prüfen: SSH-Fingerprint aus dem Agenix-Key ableiten und mit Phase 2 vergleichen, `du -sh ~` schlank:
   ```bash
   ssh-keygen -y -f ~/.ssh/id_ed25519 | ssh-keygen -lf -
   ```
6. `reboot`, normal einloggen. Fingerprint nur neu einschreiben (`fprintd-enroll`), falls nötig.

**Fertig, wenn:** ☐ Gewählte Dateien im neuen Home · ☐ Archiv unverändert · ☐ Ballast liegt nur noch im Archiv.

---

## Phase 10 — Gerätetests & Abschluss 🔧

**Was wird gemacht:** Rollback, Hibernate und Hardware werden am echten
Gerät geprüft. Danach wird die Migrations-Altlast entfernt: Kit-Stick
wischen, und das Borg-Archiv nach Abschluss der Auswahl löschen
(oder als kaltes Archiv behalten — Entscheidung liegt bei dir).

**Benötigt wird:**
- 🔧 Eingeloggtes, neu installiertes System
- Optional: zweites Medium für eine Repo-Zweitkopie, falls das Archiv bleiben soll

1. Rollback: `sudo touch /root-marker && touch ~/home-marker && sudo reboot`
   → entsperren → `/root-marker` weg, `~/home-marker` da.
2. Hibernate: `touch ~/hiber-marker && sync && systemctl hibernate`
   → einschalten/entsperren → Marker da, Sitzung fortgesetzt.
3. Sichtprüfung: Dock (an-/abstecken), Audio, WLAN, `docker ps`.
4. Abschluss-Checks: `nix flake check` grün, `systemctl --failed` leer.
5. Aufräumen:
   ```bash
   rm -rf ~/code/proj/dotfiles/.nixos-vm        # VM-Reste, falls vorhanden
   # Kit-Stick mit Klartext-Geheimnissen wischen (Phase 2)
   # Borg-Archiv erst löschen, wenn Auswahl fertig (optional, ~37 GiB):
   borg delete /mnt/borg-store/repo::pre-migration-2026-12-11 && borg compact /mnt/borg-store/repo
   ```
   Die Mounts/`borg`-Paket-Zeilen in `borg-backup.nix` kannst du danach
   streichen (Import in `private-daedalus-host/configuration.nix` entfernen,
   neu bauen) — für die Migration selbst nicht nötig.

**Fertig, wenn:** ☐ Tests grün · ☐ Keine Timer-/Job-Altlasten · ☐ Sticks/Archiv nach Wunsch bereinigt. — Migration abgeschlossen.

---

## Fehlerbehebung

| Symptom | Phase | Lösung |
|---|---|---|
| Borg fragt nach Location/TAM | 9 | `BORG_RELOCATED_REPO_ACCESS_IS_OK=yes` setzen oder einmal interaktiv bestätigen |
| `/mnt/borg-store` leer | 9 | `Externe` nicht eingesteckt (`nofail`) → einstecken, `mount /mnt/borg-store` |
| disko: „device busy“ | 7 | NVMe noch gemountet (`mount \| grep nvme0n1`) → aushängen oder ISO neu starten |
| Boot landet in Firmware | 8 | Boot-Einträge fehlen → `nixos-install` wiederholen, ESP unter `/mnt/boot` prüfen |
| DisplayLink-Build schlägt fehl | 6/8 | Zip fehlt im **Live-System** unter `/home/malbertzard/code/proj/dotfiles-files/` |
| Login-Passwort abgelehnt | 9 | LUKS-Passwort (Phase 7) ≠ Login-Passwort (Agenix-Secret `password-malbertzard`); Host-Key im Ziel vorhanden? (Phase 8) |
| Fingerprint/Bluetooth weg | 9 | Liegt in `/persist/var/lib/{fprint,bluetooth}` → Snapshot prüfen, sonst neu einrichten |
