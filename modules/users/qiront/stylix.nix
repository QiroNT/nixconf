{ lib, ... }:
{
  den.aspects.qiront.stylix.homeManager =
    { host, pkgs, ... }:
    {
      imports = [
        {
          stylix = {
            targets = {
              vscode.enable = false;
              dank-material-shell.enable = false;
            };
          };
        }

        (lib.optionalAttrs (host.class == "nixos") {
          home.packages = with pkgs; [ kdePackages.breeze-icons ];

          stylix = {
            targets = {
              qt.icons.override = {
                package = pkgs.kdePackages.breeze-icons;
                light = "breeze";
                dark = "breeze-dark";
              };
            };
          };
        })

        (lib.optionalAttrs (host.class == "darwin") {

        })
      ];
    };
}
