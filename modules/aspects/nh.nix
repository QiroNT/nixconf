{ ... }:
{
  den.aspects.nh.homeManager =
    { config, ... }:
    {
      programs.nh = {
        enable = true;
        osFlake = "${config.home.homeDirectory}/.config/nix-config";
        darwinFlake = "${config.home.homeDirectory}/.config/nix-darwin";
        homeFlake = "${config.home.homeDirectory}/.config/home-manager";
      };
    };
}
