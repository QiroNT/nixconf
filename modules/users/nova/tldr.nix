{ lib, ... }:
{
  den.aspects.nova.tldr.homeManager =
    { host, pkgs, ... }:
    {
      imports = [
        {
          home.packages = with pkgs; [ tlrc ];
        }

        (lib.optionalAttrs host.isLinux {
          services.tldr-update = {
            enable = true;
            package = pkgs.tlrc;
          };
        })

        (lib.optionalAttrs host.isDarwin {

        })
      ];
    };
}
