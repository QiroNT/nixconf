{ den, lib, ... }:
let
  experimental-features = [
    "nix-command"
    "flakes"
    "pipe-operators"
  ];
in
{
  den.aspects.nix = {
    includes = with den.aspects; [
      nix.home-standalone

      sops
    ];

    os =
      { pkgs, ... }:
      {
        nix = lib.mkMerge [
          {
            package = pkgs.nix;

            settings = {
              inherit experimental-features;

              trusted-users = [ "root" ];

              substituters = [
                "https://nix-community.cachix.org"
                "https://numtide.cachix.org"
                "https://fenix.cachix.org"
                "https://niri.cachix.org"
                "https://cache.lantian.pub/lantian" # nix-cachyos-kernel
                "https://cache.numtide.com"
              ];
              trusted-public-keys = [
                "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
                "numtide.cachix.org-1:2ps1kLBUWjxIneOy1Ik6cQjb41X0iXVXeHigGmycPPE="
                "fenix.cachix.org-1:ecJhr+RdYEdcVgUkjruiYhjbBloIEGov7bos90cZi0Q="
                "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z6oezYhGhR+3W2964="
                "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
                "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
              ];
            };
          }
        ];
      };
  };

  den.aspects.nix.home-standalone =
    { home, ... }:
    {
      homeManager =
        { pkgs, ... }:
        {
          nix = {
            package = pkgs.nix;
            settings = { inherit experimental-features; };
          };
        };
    };

}
