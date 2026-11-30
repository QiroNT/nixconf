{ den, lib, ... }:
{
  den.aspects.chino.docker = {
    nixos =
      { host, ... }:
      {
        config = lib.mkIf (host.hasAspect den.aspects.docker) {
          users.users.chino.extraGroups = [ "docker" ];
        };
      };
  };
}
