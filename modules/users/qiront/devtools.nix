{ lib, ... }:
{
  den.aspects.qiront.devtools.homeManager =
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
            nodejs_26
            pnpm
            bun
            prettier
            dprint

            # py
            uv
            black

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

            # agents
            llm-agents.antigravity-cli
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

        (lib.optionalAttrs host.isLinux {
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

        (lib.optionalAttrs host.isDarwin {

        })
      ];
    };
}
