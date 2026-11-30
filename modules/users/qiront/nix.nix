{ den, lib, ... }:
{
  den.aspects.qiront.nix = {
    nixos =
      { host, ... }:
      {
        config = lib.mkIf (host.hasAspect den.aspects.nix) {
          nix.settings.trusted-users = [ "qiront" ];
        };
      };
  };
}
