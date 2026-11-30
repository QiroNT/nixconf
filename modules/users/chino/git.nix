{ lib, ... }:
{
  den.aspects.chino.git.homeManager =
    {
      host,
      config,
      pkgs,
      ...
    }:
    {
      imports = [
        {
          home.packages = with pkgs; [
            gitu
          ];

          programs = {
            # the software people used to convince everyone else to use
            git = {
              enable = true;
              package = pkgs.gitFull;
              lfs.enable = true;

              settings = {
                user = {
                  name = "Chino Moka";
                  email = "i@chino.dev";
                };

                # main good
                init.defaultBranch = "main";

                # should be default
                diff.algorithm = "histogram";

                # why merge when you can stash & rebase
                pull.rebase = "true";

                # let git resolve conflicts for you
                rerere.enabled = "true";

                # the one git command that have nothing to do with git
                # (this options makes branches display in grid, much better experience)
                column.ui = "auto";

                # actually, vscode does this by default and it's much better,
                # should set this in cli too
                branch.sort = "-committerdate";

                # i still left wondering how on earth would i configure repo maintenance
                # per host perhaps? not pretty tho

                # tutorial: https://git-send-email.io/
                # auth with $ git config --global sendemail.smtpPass 'app password'
                sendemail = {
                  smtpserver = "shadow.mxrouting.net";
                  smtpserverport = "465";
                  smtpencryption = "ssl";
                  smtpuser = "i@chino.dev";
                };
              };
            };

            # the thing i use to auth the thing just above
            gh.enable = true; # ok it's github cli

            # idk what im missing out before
            difftastic = {
              enable = true;
              git.enable = true;
            };

            lazygit = {
              enable = true;
              enableBashIntegration = true;
              enableZshIntegration = true;
            };
          };
        }

        (lib.optionalAttrs (lib.hasSuffix "-linux" host.system) {
          # for git credentials
          home.packages = with pkgs; [ libsecret ];
          programs.git.settings = {
            credential.helper = "${config.home.profileDirectory}/bin/git-credential-libsecret";
          };
        })

        (lib.optionalAttrs (lib.hasSuffix "-darwin" host.system) {

        })
      ];
    };
}
