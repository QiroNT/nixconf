{ den, ... }:
{
  den.hosts.x86_64-linux.chinos-twr24.users = {
    qiront = { };
  };

  den.aspects.chinos-twr24 = {
    includes = with den.aspects; [
      profile.desktop
      profile.personal

      binfmt
      bluetooth
      nvidia
      secure-boot
      wireless
    ];

    nixos =
      { pkgs, ... }:
      {
        imports = [
          ./_nixos/hardware.nix
        ];

        # this doesn't need to be touched,
        # touching it will definitely break things, so beware
        system.stateVersion = "24.05";

        boot = {
          kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore-lto;
          kernelModules = [ "rtw89_8852be" ];
          extraModprobeConfig = ''
            options rtw89_pci disable_aspm_l1=y disable_aspm_l1ss=y disable_clkreq=y
            options rtw89_core disable_ps_mode=y
          '';
        };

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
            size = builtins.floor (68.5 * 1024);
          }
        ];

        # technically given, but half built myself
        networking.hostName = "chinos-twr24";

        time.timeZone = "Australia/Sydney";
        i18n.defaultLocale = "en_US.UTF-8";

        # https://github.com/NixOS/nixpkgs/issues/133715
        environment.sessionVariables = {
          STEAM_FORCE_DESKTOPUI_SCALING = "1.5";
        };
      };

    provides.to-users.homeManager.home.stateVersion = "24.05";
  };
}
