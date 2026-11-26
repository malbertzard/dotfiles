# NixOS rices

A rice is an optional module imported by the minimal flavor when `host.rice` is
set. Create `devices/nixos/ricings/<name>.nix` and set `rice = "<name>";` on the
host in `devices/hosts.nix`.

The module receives the usual NixOS arguments. Put system-level parts of a rice
here, such as display managers, compositors, fonts, and services.
