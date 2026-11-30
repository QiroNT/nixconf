{ den, ... }:
{
  den.aspects.yuri.profile.base.includes = with den.aspects.yuri; [
    cli
    git
    helix
    stylix
    tldr
  ];
}
