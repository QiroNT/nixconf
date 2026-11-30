{ lib, ... }:
{
  den.aspects.chino.stylix.homeManager =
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

        (lib.optionalAttrs (lib.hasSuffix "-linux" host.system) {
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

        (lib.optionalAttrs (lib.hasSuffix "-darwin" host.system) {

        })
      ];
    };
}
