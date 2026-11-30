{ den, lib, ... }:
{
  den.aspects.nova.nix = {
    nixos =
      { host, ... }:
      {
        config = lib.mkIf (host.hasAspect den.aspects.nix) {
          nix.settings.trusted-users = [ "nova" ];
        };
      };
  };
}
