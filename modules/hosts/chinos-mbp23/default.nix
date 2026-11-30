{ den, ... }:
{
  den.hosts.aarch64-darwin.chinos-mbp23.users = {
    qiront = { };
  };

  den.aspects.chinos-mbp23 = {
    includes = with den.aspects; [
      profile.base
      profile.desktop
      profile.personal
    ];

    darwin = {
      # used for backwards compatibility, please read the changelog before changing.
      # $ darwin-rebuild changelog
      system.stateVersion = 4;

      users.users.qiront.home = "/Users/qiront";
    };

    provides.to-users.homeManager.home.stateVersion = "24.05";

    provides.qiront.homeManager.programs.git.includes = [
      {
        condition = "gitdir:~/Projects/unsw/";
        contents = {
          user = {
            name = "Chino ZHOU";
            email = "z5645020@ad.unsw.edu.au";
          };
        };
      }
    ];
  };
}
