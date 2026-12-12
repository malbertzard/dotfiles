# Migration: ext4 → disko + Impermanence + Borg

Schritt-für-Schritt vom aktuellen Laptop zur fertigen Installation.
Jede Phase hat eine klare Grenze: **Kontext** (wo/wie du arbeitest),
**Start** (Voraussetzung), **Ziel** (Ergebnis) und **Fertig, wenn**
(Nachweis). **🛑 Stopp** heißt: nicht weitermachen, erst Fehler klären.

| Kontext | Bedeutung |
|---|---|
| 💻 Aktueller Laptop | Normale Shell als Benutzer `malbertzard`, `sudo` wo nötig |
| 🧪 VM-Gast | Konsole/Fenster der Test-VM, Login `malbertzard` / Passwort `disko` |
| 💿 Live-ISO | Root-Shell im Installer-System (`sudo -i`, Passwort `disko`) |
| 🔧 Neu installiert | Root-Shell auf dem Konsole (Ctrl+Alt+F3) des neuen Systems |

## Ausgangslage

| | |
|---|---|
| Aktuell | `private-daedalus-host`, ext4 auf `nvme0n1p2`, Stand 2026-11-27 |
| Neue Config | `disko-framework.nix` + `impermanence-btrfs.nix` + `borg-backup.nix` im Repo |
| Borg-Archiv | `pre-migration-2026-12-11` in `borg-store.img` auf der NTFS-Platte `Externe` (83,79 GB, ohne `.cache`, `.nix-profile`, Trash, `.nixos-vm`) |
| Geheimnisse | `~/code/proj/dotfiles-secrets/` (`*.hash`, `borg-passphrase`, `borg.key`), `~/code/proj/dotfiles-files/displaylink-630.zip` |
| Zielplatte | SN770 500 GB, Seriennummer `24160G800944` |
| Zielzustand | GPT, Dual-LUKS, LVM+btrfs (`@root/@nix/@persist`, `@home`), 16-GiB-Swap, Root wird bei jedem Kaltstart zurückgesetzt, täglicher Borg-Job nach `/mnt/borg-store/repo` |

## Phasenübersicht

| Phase | Ziel | Fertig, wenn |
|---|---|---|
| 1 Sichern & prüfen | Wiederherstellbare Kopie beweisen | Borg öffnet, Hash stimmt, USB-Kit liegt bereit |
| 2 VM testen | Rollback + Hibernate gefahrlos erproben | Marker verhalten sich wie vorgesehen |
| 3 ISO bauen | Installer mit exakt dieser Config | ISO liegt auf dem Ventoy-Stick |
| 4 Live starten | Root-Shell + Zielplatte zweifelsfrei identifiziert | Seriennummer `24160G800944` bestätigt |
| 5 Dateien bereitstellen | Alle Eingaben an den erwarteten Pfaden | Hashes, Borg-Geheimnisse, Treiber-Zip vorhanden |
| 6 disko | Neue Plattenaufteilung erzeugen | `/mnt` mit neuem Layout gemountet |
| 7 Installieren | Bootfähiges NixOS auf der neuen Platte | Boot-Einträge unter `/mnt/boot/loader/entries` |
| 8 Erststart & auswählen | System bootet allein, Dateien einzeln zurückholen | Fingerprint stimmt, Archiv unverändert, Home schlank |
| 9 Gerätetests | Verhalten auf der echten Hardware beweisen | Rollback + Hibernate laufen auf dem Framework |
| 10 Backup & Aufräumen | Neues System sichert sich selbst, Reste entfernt | Timer aktiv, zweite Kopie, Checks grün |

---

## Phase 1 — Sichern & prüfen 💻

**Start:** Neuer Repo-Stand (disko/Borg/Impermanence) ist uncommitted oder ungetestet.
**Ziel:** Es existiert eine nachweislich lesbare Kopie aller Daten, bevor irgendetwas zerstört wird.

1. Netzteil + `Externe` anschließen. Repo speichern und prüfen:
   ```bash
   cd ~/code/proj/dotfiles && git add -A && git commit -m "feat: declarative borg job + persist gaps"  # falls nötig
   nix flake check
   ```
2. 🛑 Borg gegenprüfen — Image mounten, Archiv listen, eine Datei vergleichen, sauber aushängen:
   ```bash
   IMG=/run/media/malbertzard/Externe/borg-store.img
   sudo install -d /mnt/borg-audit && LOOP=$(sudo losetup -f --show "$IMG") && sudo mount "$LOOP" /mnt/borg-audit
   export BORG_PASSPHRASE="$(cat ~/code/proj/dotfiles-secrets/borg-passphrase)"
   borg info /mnt/borg-audit/repo && borg list /mnt/borg-audit/repo   # nur pre-migration-2026-12-11
   borg extract --stdout /mnt/borg-audit/repo::pre-migration-2026-12-11 home/malbertzard/code/proj/dotfiles/flake.nix | sha256sum
   sha256sum ~/code/proj/dotfiles/flake.nix                            # muss übereinstimmen
   sudo umount /mnt/borg-audit && sudo losetup -d "$LOOP" && unset BORG_PASSPHRASE
   ```
   Optional (ca. 6 Min.): `borg check --repository-only /mnt/borg-audit/repo` vor dem Aushängen.
3. 🛑 Was Borg **nicht** enthält, sichern (altes `/persist`, Docker, Libvirt) — nur wenn du Volumes/VMs brauchst:
   ```bash
   EXT=/run/media/malbertzard/Externe/pre-migration-rootfs-2026-12
   sudo install -d "$EXT" && sudo rsync -a /persist/ "$EXT/persist/"
   for d in docker libvirt; do [ -d /var/lib/$d ] && sudo rsync -a /var/lib/$d/ "$EXT/var-lib-$d/"; done
   ```
4. Installations-Kit auf einen **separaten USB-Stick** kopieren (Repo ohne VM-Platten, Geheimnisse, Treiber-Zip, Fingerprint):
   ```bash
   STICK=/run/media/malbertzard/<STICK-LABEL>
   ssh-keygen -lf ~/.ssh/id_ed25519.pub | tee ~/ssh-fingerprint.txt
   rsync -a --exclude .nixos-vm ~/code/proj/dotfiles/ "$STICK/dotfiles/"
   cp -a ~/code/proj/dotfiles-secrets ~/code/proj/dotfiles-files ~/ssh-fingerprint.txt "$STICK/"
   ls "$STICK/dotfiles-secrets"   # *.hash, borg-passphrase, borg.key
   ```

**Fertig, wenn:** ☐ `nix flake check` grün · ☐ Borg-Hashes identisch · ☐ USB-Kit vollständig · ☐ Laptop läuft unverändert weiter.

---

## Phase 2 — VM testen 🧪

**Start:** Phase 1 fertig. **Ziel:** Rollback und Hibernate am Wegwerf-System beweisen.

1. Gast starten (LUKS-Passphrase `disko`, beide Volumes):
   ```bash
   cd ~/code/proj/dotfiles
   nix run -L '.#nixosConfigurations.test-momus-vm.config.system.build.vmWithDisko'
   ```
2. Rollback: einloggen, Marker setzen, neu starten, prüfen:
   ```bash
   touch ~/persist-marker && sudo touch /root-marker && sync && sudo reboot
   ls ~/persist-marker   # muss existieren
   ls /root-marker       # muss fehlen
   ```
3. Hibernate (gleicher Gast): `touch ~/hiber-marker && sync && systemctl hibernate`
   → Befehl aus Schritt 1 erneut ausführen, entsperren → `ls ~/hiber-marker` muss existieren.
4. Gast mit `poweroff` herunterfahren.

**Fertig, wenn:** ☐ Root-Marker weg, Home-Marker da · ☐ Hibernate-Marker da.
**🛑 Stopp, wenn:** eines davon fehlschlägt — Config jetzt fixen, nicht auf der Hardware.

---

## Phase 3 — ISO bauen 💻

**Start:** Phase 2 bestanden. **Ziel:** Bootfähiger Installer mit exakt der getesteten Config.

1. Ventoy-Stick einstecken, Einhängepunkt unter `/run/media/malbertzard/` bestimmen.
2. ISO bauen und exportieren:
   ```bash
   cd ~/code/proj/dotfiles
   ./scripts/update-ventoy-iso.sh --dir /run/media/malbertzard/<VENTOY-LABEL>
   ```

**Fertig, wenn:** ☐ `framework-daedalus-live.iso` wird am Ende gelistet.

---

## Phase 4 — Live starten & Platte prüfen 💿

**Start:** Phase 3 fertig, Netzteil angeschlossen.
**Ziel:** Root-Shell im Installer; Zielplatte zweifelsfrei identifiziert. Noch wird nichts verändert.

1. Alles außer Ventoy- und Kit-Stick abstecken (besonders `Externe`).
2. Einschalten → Firmware-Bootmenü (Framework: F12) → USB-Stick (UEFI) booten.
3. Als `malbertzard` (`disko`) anmelden, Terminal öffnen, Root werden: `sudo -i`
4. Netzwerk prüfen (Ethernet bevorzugt; WLAN: `nmcli dev wifi connect <SSID> password <pw>`):
   ```bash
   ip link && nmcli device status && ping -c1 cache.nixos.org
   ```
5. 🛑 Zielplatte bestätigen — Seriennummer muss `24160G800944` sein:
   ```bash
   lsblk -d -o NAME,MODEL,SIZE,SERIAL
   readlink -f /dev/disk/by-id/nvme-WD_BLACK_SN770_500GB_24160G800944
   ```

**Fertig, wenn:** ☐ Root-Shell aktiv · ☐ Netz da · ☐ Seriennummer stimmt.
**🛑 Stopp, wenn:** Seriennummer abweicht oder kein Netz — nichts formatieren.

---

## Phase 5 — Dateien bereitstellen 💿

**Start:** Kit-Stick gemountet (meist automatisch). **Ziel:** Alle Eingaben an den absoluten Pfaden, die Installer/Build erwarten.

```bash
STICK=/run/media/malbertzard/<STICK-LABEL>
install -d ~/code/proj
cp -a "$STICK/dotfiles" ~/code/proj/dotfiles
install -d -m 700 ~/code/proj/dotfiles-secrets
cp -a "$STICK/dotfiles-secrets/." ~/code/proj/dotfiles-secrets/ && chmod 600 ~/code/proj/dotfiles-secrets/*
install -d ~/code/proj/dotfiles-files
cp "$STICK/dotfiles-files/displaylink-630.zip" ~/code/proj/dotfiles-files/
ls ~/code/proj/dotfiles-secrets   # malbertzard.hash root.hash borg-passphrase borg.key
```

> Warum zweimal kopieren? Der Build läuft im **Live-System** (hierher gehört die Treiber-Zip), die Aktivierung im **Zielsystem** (Phase 7 kopiert daher erneut nach `/mnt/...`).

**Fertig, wenn:** ☐ Repo, Hashes, Borg-Geheimnisse, DisplayLink-Zip wie oben gelistet/vorhanden.

---

## Phase 6 — disko ausführen 💿 ⚠️ Grenze

> ⚠️ **Punkt ohne Rückkehr:** Ab hier wird die interne Platte formatiert. Weiter nur, wenn Phase 1 (Borg-Hash) und Phase 4 (Seriennummer) bestanden sind.

**Start:** Phase 5 fertig. **Ziel:** Neue Plattenaufteilung (GPT, Dual-LUKS, LVM+btrfs, Swap) unter `/mnt`.

1. Neue LUKS-Passphrase festlegen (gilt für `cryptsystem` **und** `crypthome`):
   ```bash
   nix run github:nix-community/disko -- --mode install \
     --flake ~/code/proj/dotfiles#private-daedalus-host
   ```
2. Ergebnis prüfen:
   ```bash
   lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS
   findmnt /mnt /mnt/boot /mnt/home /mnt/persist /mnt/nix
   ```

**Fertig, wenn:** ☐ Neue Filesysteme unter `/mnt` gemountet. (Fehler hier? disko einfach erneut laufen lassen — sonst ist noch nichts passiert.)

---

## Phase 7 — Installieren 💿

**Start:** Phase 6 fertig. **Ziel:** Vollständiges, bootfähiges NixOS auf der neuen Platte.

1. Repo + Geheimnisse ins Ziel-Home kopieren (Aktivierung liest die Hashes über diese Pfade):
   ```bash
   install -d /mnt/home/malbertzard/code/proj
   rsync -a --exclude .nixos-vm ~/code/proj/dotfiles/ /mnt/home/malbertzard/code/proj/dotfiles/
   install -d -m 700 /mnt/home/malbertzard/code/proj/dotfiles-secrets
   cp -a ~/code/proj/dotfiles-secrets/. /mnt/home/malbertzard/code/proj/dotfiles-secrets/
   ```
2. Installieren (keine Passwort-Abfragen; systemd-boot geht auf die ESP):
   ```bash
   nixos-install --root /mnt --flake /mnt/home/malbertzard/code/proj/dotfiles#private-daedalus-host
   ```
3. Vor dem Neustart prüfen: `ls /mnt/boot/loader/entries && ls /mnt/home/malbertzard/code/proj/dotfiles-secrets && sync`
4. `reboot` — USB-Sticks entfernen.

**Fertig, wenn:** ☐ Boot-Einträge vorhanden · ☐ Geheimnisse im Ziel · ☐ System startet neu.

---

## Phase 8 — Erststart & auswählen 🔧

**Start:** Neues System gebootet, `Externe` zur Hand.
**Ziel:** Bootkette steht; danach das Archiv **durchsuchen** und nur gewählte Dateien ins schlanke neue Home holen — kein Voll-Restore.

1. Boot: Bei LUKS (Phase 6) entsperren → SDDM-Login mit dem **echten** Passwort (`malbertzard.hash`) → Konsole (Ctrl+Alt+F3) → `sudo -i`.
2. `Externe` + Image mounten (sind deklariert, evtl. noch nicht gemountet):
   ```bash
   mount /run/media/malbertzard/Externe && mount /mnt/borg-store
   findmnt /mnt/borg-store
   ```
3. Archiv schreibgeschützt einhängen und **erst schauen, dann kopieren**:
   ```bash
   export BORG_PASSPHRASE="$(cat /home/malbertzard/code/proj/dotfiles-secrets/borg-passphrase)"
   export BORG_RELOCATED_REPO_ACCESS_IS_OK=yes
   install -d /mnt/borg-archive
   borg mount /mnt/borg-store/repo::pre-migration-2026-12-11 /mnt/borg-archive
   du -sh /mnt/borg-archive/home/malbertzard/* /mnt/borg-archive/home/malbertzard/.[!.]* 2>/dev/null | sort -h
   ```
4. Nur Gewähltes kopieren (als Root, Besitzer bleiben erhalten). Beispiele — je nach Bedarf:
   ```bash
   SRC=/mnt/borg-archive/home/malbertzard; DST=/home/malbertzard
   rsync -a --progress "$SRC/.ssh" "$DST/"
   rsync -a --progress "$SRC/code/<projekt>" "$DST/code/"
   rsync -a --progress "$SRC/Dokumente/<datei-oder-ordner>" "$DST/Dokumente/"
   borg umount /mnt/borg-archive   # Archiv bleibt unverändert
   ```
   Kandidaten: `~/.ssh`, einzelne Projekte, `Dokumente`/`Bilder`/`Downloads`-Auswahl, `Zotero`, Browser-/Mail-Profile. Rest bleibt im Archiv.
5. Optional: alte `machine-id` übernehmen (sonst die frische behalten — beides ok):
   ```bash
   borg extract --stdout /mnt/borg-store/repo::pre-migration-2026-12-11 \
     tmp/opencode/borgimg/etc-staging/machine-id > /persist/etc/machine-id
   ```
6. Optional, gleiche Auswahl-Regel für den Phase-1-Snapshot (vor dem Start der Dienste):
   ```bash
   EXT=/run/media/malbertzard/Externe/pre-migration-rootfs-2026-12
   ls "$EXT/var-lib-docker/volumes" "$EXT/var-lib-libvirt/images" 2>/dev/null
   systemctl stop docker libvirtd 2>/dev/null
   cp -a "$EXT/var-lib-docker/volumes/<volume>" /persist/var/lib/docker/volumes/
   ```
7. Prüfen: `ssh-keygen -lf ~/.ssh/id_ed25519.pub` muss dem Phase-1-Wert entsprechen (nur falls `~/.ssh` kopiert wurde) · `du -sh ~` muss schlank aussehen.
8. `reboot`, normal einloggen. Fingerprint nur neu einschreiben (`fprintd-enroll`), falls die persistierte Enrollment nicht greift.

**Fertig, wenn:** ☐ Gewählte Dateien im neuen Home · ☐ Archiv unverändert · ☐ Übriger Ballast liegt nur noch im Archiv.

---

## Phase 9 — Gerätetests 🔧

**Start:** Phase 8 fertig eingeloggt. **Ziel:** Was die VM in Phase 2 bewiesen hat, auf der Hardware bestätigen.

1. Rollback: `sudo touch /root-marker && touch ~/home-marker && sudo reboot` → entsperren → `/root-marker` weg, `~/home-marker` da.
2. Hibernate: `touch ~/hiber-marker && sync && systemctl hibernate` → einschalten → entsperren → Marker da, Sitzung fortgesetzt.
3. Sichtprüfung: `docker ps`, Audio, WLAN-Reconnect, DisplayLink-Dock einmal ab-/anstecken.

**Fertig, wenn:** ☐ Rollback ok · ☐ Hibernate ok · ☐ Hardware unauffällig.

---

## Phase 10 — Erstes Backup & Aufräumen 🔧

**Start:** Phase 9 bestanden. **Ziel:** Das neue System sichert sich selbst; Migrations-Reste sind weg.

1. Erster deklarativer Lauf + Kontrolle:
   ```bash
   sudo systemctl start borgbackup-job-home
   journalctl -u borgbackup-job-home -n 50 --no-pager
   borg-job-home list   # pre-migration-2026-12-11 + neues (schlankes) Archiv
   systemctl list-timers borgbackup-job-home.timer
   ```
   Zusätzlich eine Datei aus dem neuen Archiv testweise extrahieren und Hash vergleichen.
2. Zweite Kopie des Repos auf ein anderes Medium: beide Mounts aushängen, `borg-store.img` kopieren.
3. `pre-migration-2026-12-11` **behalten**, bis die Auswahl in Phase 8 abgeschlossen ist. Erst dann löschen (`borg-job-home delete ::pre-migration-2026-12-11` + `borg-job-home compact`, ~37 GiB frei). Prune fasst es nie an.
4. Kit-Stick mit den Klartext-Geheimnissen wischen, VM-Reste löschen (`rm -rf ~/code/proj/dotfiles/.nixos-vm`).
5. `nix flake check` + `systemctl --failed` (muss leer sein), Ventoy-ISO auffrischen (`./scripts/update-ventoy-iso.sh --dir …`).

**Fertig, wenn:** ☐ Timer aktiv, neues Archiv verifiziert · ☐ Repo doppelt vorhanden · ☐ Stick gewischt · ☐ Checks grün. — Migration abgeschlossen.

---

## Fehlerbehebung

| Symptom | Phase | Lösung |
|---|---|---|
| Borg fragt nach Location/TAM | 8 | `BORG_RELOCATED_REPO_ACCESS_IS_OK=yes` gesetzt? Sonst einmal interaktiv bestätigen |
| `/mnt/borg-store` leer | 8 | `Externe` nicht eingesteckt (`nofail`) → einstecken, `mount /mnt/borg-store` |
| disko: „device busy“ | 6 | NVMe noch gemountet (`mount \| grep nvme0n1`) → aushängen oder ISO neu starten |
| Boot landet im Firmware-Setup | 7 | Boot-Einträge fehlen → `nixos-install` wiederholen, ESP unter `/mnt/boot` prüfen |
| DisplayLink-Build schlägt fehl | 5/7 | Zip fehlt im **Live-System** unter `/home/malbertzard/code/proj/dotfiles-files/` |
| Login-Passwort abgelehnt | 8 | LUKS-Passwort (Phase 6) ≠ Login-Passwort (`malbertzard.hash`) |
| Fingerprint/Bluetooth weg | 8 | Liegt in `/persist/var/lib/{fprint,bluetooth}` → Snapshot prüfen, sonst neu einrichten |
