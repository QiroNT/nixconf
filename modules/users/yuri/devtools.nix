{ lib, ... }:
{
  den.aspects.yuri.devtools.homeManager =
    { host, pkgs, ... }:
    {
      imports = [
        {
          home.packages = with pkgs; [
            # nix stuff
            nixd # nix language server
            nixfmt
            deadnix
            statix

            # databases
            sqlite

            # c
            autoconf
            automake
            cmake

            # js
            nodejs_26
            bun
            dprint

            # py
            uv

            # go
            go

            # rust
            rustup
            sccache

            # lua
            luajit

            # docker / k8s
            dive
          ];
        }

        (lib.optionalAttrs host.isLinux {
          home.packages = with pkgs; [
            # c
            gcc
          ];
        })

        (lib.optionalAttrs host.isDarwin {

        })
      ];
    };
}
