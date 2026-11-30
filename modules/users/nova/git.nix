{ lib, ... }:
{
  den.aspects.nova.git.homeManager =
    { host, pkgs, ... }:
    {
      imports = [
        {
          home.packages = with pkgs; [
            lazygit
            gitu
          ];

          programs = {
            # the software people used to convince everyone else to use
            git = {
              enable = true;
              package = pkgs.git.override {
                sendEmailSupport = true;
                withSsh = true;
                withLibsecret = !pkgs.stdenvNoCC.isDarwin;
              };
              lfs.enable = true;
            };

            # the thing i use to auth the thing just above
            gh.enable = true; # ok it's github cli
          };
        }

        (lib.optionalAttrs (host.class == "nixos") {

        })

        (lib.optionalAttrs (host.class == "darwin") {

        })
      ];
    };
}
