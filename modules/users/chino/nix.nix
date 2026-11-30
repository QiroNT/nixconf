{ den, lib, ... }:
{
  den.aspects.chino.nix = {
    nixos =
      { host, ... }:
      {
        config = lib.mkIf (host.hasAspect den.aspects.nix) {
          nix.settings.trusted-users = [ "chino" ];
        };
      };
  };
}
