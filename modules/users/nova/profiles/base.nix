{ den, ... }:
{
  den.aspects.nova.profile.base.includes = with den.aspects.nova; [
    cli
    devtools
    git
    helix
    stylix
    tldr
  ];
}
