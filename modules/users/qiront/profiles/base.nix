{ den, ... }:
{
  den.aspects.qiront.profile.base.includes = with den.aspects.qiront; [
    cli
    devtools
    git
    helix
    stylix
    tldr
    zellij
    zsh
  ];
}
