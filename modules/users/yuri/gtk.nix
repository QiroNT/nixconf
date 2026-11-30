{ lib, ... }:
{
  den.aspects.yuri.gtk.homeManager =
    { host, pkgs, ... }:
    lib.optionalAttrs (host.class == "nixos") {
      gtk = {
        enable = true;
        iconTheme = {
          package = pkgs.papirus-icon-theme;
          name = "Papirus";
        };
      };
    };
}
