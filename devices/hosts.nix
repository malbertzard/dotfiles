# NixOS host inventory. Reuses personal.lib.hosts for shared fields; only
# NixOS-specific extensions live here.
{ personalHosts }:
{
  nixos = personalHosts.nixos // {
    # Stable UIDs; password hashes are agenix secrets (devices/secrets/).
    users = [
      {
        name = personalHosts.nixos.user;
        uid = 1000;
      }
    ];
    hardware = "framework-13-7040-amd";
  };
}
