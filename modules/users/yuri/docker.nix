{ den, lib, ... }:
{
  den.aspects.yuri.docker = {
    nixos =
      { host, ... }:
      {
        config = lib.mkIf (host.hasAspect den.aspects.docker) {
          users.users.yuri.extraGroups = [ "docker" ];
        };
      };
  };
}
