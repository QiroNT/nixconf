{ den, lib, ... }:
{
  den.aspects.yuri.nix = {
    nixos =
      { host, ... }:
      {
        config = lib.mkIf (host.hasAspect den.aspects.nix) {
          nix.settings.trusted-users = [ "yuri" ];
        };
      };
  };
}
