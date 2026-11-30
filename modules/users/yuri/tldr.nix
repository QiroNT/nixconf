{ lib, ... }:
{
  den.aspects.yuri.tldr.homeManager =
    { host, pkgs, ... }:
    {
      imports = [
        {
          home.packages = with pkgs; [ tlrc ];
        }

        (lib.optionalAttrs (host.class == "nixos") {
          services.tldr-update = {
            enable = true;
            package = pkgs.tlrc;
          };
        })

        (lib.optionalAttrs (host.class == "darwin") {

        })
      ];
    };
}
