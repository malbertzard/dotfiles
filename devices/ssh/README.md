# NixOS host SSH identity for agenix

Private key (`ssh_host_ed25519_key`) is gitignored. Public key is committed and
listed in `devices/secrets/secrets.nix`.

Install during bootstrap:

```bash
sudo mkdir -p /mnt/etc/ssh
sudo cp ssh_host_ed25519_key{,.pub} /mnt/etc/ssh/
sudo chmod 600 /mnt/etc/ssh/ssh_host_ed25519_key
```

Age decrypts with `/etc/ssh/ssh_host_ed25519_key` (see `agenix.nix`).
