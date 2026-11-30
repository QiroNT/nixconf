{ den, ... }:
{
  den.aspects.qiront.profile.base.includes = with den.aspects.qiront; [
    cli
    git
    helix
    stylix
    tldr
    zellij
    zsh
  ];
}
