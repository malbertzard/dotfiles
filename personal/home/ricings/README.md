# Home Manager rices

A rice is an optional module imported by a profile when `host.rice` (or
`config.dotfiles.rice`) is set. Create `personal/home/ricings/<name>.nix` and set
`rice = "<name>";` on the host in `personal/hosts.nix` and `devices/hosts.nix`.

The module receives the usual Home Manager arguments. Keep complex assets in the
rice repository or fetch them with fixed-output derivations.
