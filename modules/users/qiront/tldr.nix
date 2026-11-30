{ ... }:
{
  den.aspects.qiront.tldr.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [ tlrc ];
      services.tldr-update = {
        enable = true;
        package = pkgs.tlrc;
      };
    };
}
