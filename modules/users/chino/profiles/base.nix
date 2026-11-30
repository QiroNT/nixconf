{ den, ... }:
{
  den.aspects.chino.profile.base.includes = with den.aspects.chino; [
    cli
    git
    helix
    stylix
    tldr
    zellij
    zsh
  ];
}
