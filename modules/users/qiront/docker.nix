{ den, lib, ... }:
{
  den.aspects.qiront.docker = {
    nixos =
      { host, ... }:
      {
        config = lib.mkIf (host.hasAspect den.aspects.docker) {
          users.users.qiront.extraGroups = [ "docker" ];
        };
      };
  };
}
