{ lib, ... }:
{
  den.aspects.chino.devtools.homeManager =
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
            man-pages
            stdmanpages

            # js
            nodejs_24
            # (corepack.override { nodejs = nodejs_24; })
            pnpm
            bun
            dprint

            # py
            uv

            # go
            go

            # rust
            rustup
            sccache
            bacon
            cargo-edit

            # lua
            luajit

            # scheme
            racket

            # docker / k8s
            dive

            # cloud
            google-cloud-sdk
          ];

          programs = {
            cargo = {
              enable = true;
              package = null;
              settings = {
                build.rustc-wrapper = lib.getExe pkgs.sccache;
              };
            };
          };
        }

        (lib.optionalAttrs (lib.hasSuffix "-linux" host.system) {
          home.packages = with pkgs; [
            # c
            gcc
            acl.man
            attr.man
            keyutils.man
            libcap.man
            libseccomp.man
            liburing.man
            numactl.man
            rdma-core.man
          ];
        })

        (lib.optionalAttrs (lib.hasSuffix "-darwin" host.system) {

        })
      ];
    };
}
