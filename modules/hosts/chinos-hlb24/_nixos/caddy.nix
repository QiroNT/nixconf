{
  self,
  lib,
  pkgs,
  config,
  ...
}:
let
  certdxPort = 17381;
  caddyCertdxData = "/var/lib/caddy-certdx";
in
{
  services.caddy = {
    enable = true;
    package = pkgs.caddy.withPlugins {
      plugins = [ "pkg.para.party/certdx/exec/caddytls@v0.10.0" ];
      hash = "sha256-ouwVxpVY3lemQGVZoMuRqyydCdZC4XlDjbdREA6h2J0=";
    };
    openFirewall = true;

    # logFormat = lib.mkForce "level INFO";

    globalConfig =
      let
        cert = name: ''
          certificate nixos-caddy-${name} {
            ${name}.internal.chino.dev
          }
        '';
      in
      ''
        auto_https off
        certdx {
          http {
            main_server {
              url https://certdx.internal.chino.dev:${toString certdxPort}
              authMethod mtls
              pem ${caddyCertdxData}/mtls/client.pem
            }
          }
          ${cert "immich"}
          ${cert "llm"}
          ${cert "magpie"}
          ${cert "orca"}
        }
      '';

    virtualHosts =
      let
        certdx = name: ''
          tls {
            get_certificate certdx nixos-caddy-${name}
          }
        '';
      in
      {
        "immich.internal.chino.dev".extraConfig = certdx "immich" + ''
          reverse_proxy http://localhost:2283
        '';
        "llm.internal.chino.dev".extraConfig = certdx "llm" + ''
          reverse_proxy http://localhost:11434
        '';
        "magpie.internal.chino.dev".extraConfig = certdx "magpie" + ''
          reverse_proxy http://localhost:3430
        '';
        "orca.internal.chino.dev".extraConfig = certdx "orca" + ''
          reverse_proxy http://127.0.0.1:6768
        '';
      };
  };

  sops.secrets =
    let
      files = [ "mtls/client.pem" ];
      conf =
        file:
        lib.nameValuePair "chinos-hlb24/caddy-certdx/${file}" {
          sopsFile = "${self}/secrets/chinos-hlb24.yaml";
          path = "${caddyCertdxData}/${file}";
          owner = config.users.users.caddy.name;
          group = config.users.users.caddy.group;
          restartUnits = [ "caddy.service" ];
        };
    in
    files |> map conf |> builtins.listToAttrs;
}
