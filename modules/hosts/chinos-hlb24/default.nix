{ self, den, ... }:
{
  den.hosts.x86_64-linux.chinos-hlb24.users = {
    nova = { };
    qiront = { };
    yuri = { };
  };

  den.aspects.chinos-hlb24 = {
    includes = with den.aspects; [
      profile.base

      docker
      forgejo
      kernel-latest
      orca
      satisfactory
      sidestore-vpn
      vaultwarden
      wireless

      # monerod
    ];

    nixos = {
      imports = [
        ./_nixos/hardware.nix
        ./_nixos/wg-quick.nix
        ./_nixos/cloudflared.nix
        ./_nixos/caddy.nix
        ./_nixos/certdx.nix
        ./_nixos/docker
      ];

      _module.args.self = self;

      # this doesn't need to be touched,
      # touching it will definitely break things, so beware
      system.stateVersion = "24.05";

      boot.initrd.kernelModules = [ "amdgpu" ];
      hardware.graphics.enable = true;

      # fix file system options
      fileSystems = {
        "/".options = [ "compress=zstd:1" ];
        "/home".options = [ "compress=zstd:1" ];
        "/nix".options = [
          "compress=zstd:1"
          "noatime"
        ];
        "/swap".options = [ "noatime" ];
        "/boot".options = [
          "noatime"
          "errors=remount-ro"
        ];
      };
      swapDevices = [
        {
          device = "/swap/swapfile";
          size = builtins.floor (4.5 * 1024);
        }
      ];

      networking.hostName = "chinos-hlb24"; # first homelab

      time.timeZone = "Australia/Sydney";
      i18n.defaultLocale = "en_US.UTF-8";

      networking.firewall.allowedUDPPorts = [
        34197
      ];

      networking.nat = {
        enable = true;
        internalInterfaces = [ "ve-*" ];
        externalInterface = "enp1s0";
      };

      # networkd's `80-container-ve.network` overrides the container's
      # network for some reason
      systemd.network.networks."05-nixos-containers" = {
        matchConfig.Name = "ve-*";
        linkConfig.Unmanaged = true;
      };

      # exit node
      services.tailscale.useRoutingFeatures = "server";
    };

    provides.to-users.homeManager.home.stateVersion = "24.05";
  };
}
