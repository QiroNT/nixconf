{ inputs, den, ... }:
{
  den.aspects.profile.base = {
    includes = with den.aspects; [
      bees
      home-manager
      nix
      nixpkgs
      sing-box
      sops
      stylix
    ];

    os = {
      # create /etc/zshrc that loads the environment
      programs.zsh.enable = true;
    };

    nixos =
      { pkgs, ... }:
      {
        imports = [
          inputs.srvos.nixosModules.common
          inputs.srvos.nixosModules.mixins-terminfo
        ];

        # packages installed in system profile. to search by name, run:
        # $ nix-env -qaP | grep wget
        environment.systemPackages = with pkgs; [
          sbctl # debug secure boot
        ];

        boot = {
          loader = {
            efi.canTouchEfiVariables = true;
            systemd-boot.enable = true;
            timeout = 0; # apparently you can just press space
          };
          initrd = {
            compressor = "zstd";
            compressorArgs = [
              "-19"
              "-T0"
            ];
          };
        };

        # firmware updates
        services.fwupd.enable = true;

        services.btrfs.autoScrub = {
          enable = true;
          interval = "weekly";
          fileSystems = [ "/" ];
        };

        networking.networkmanager.enable = true; # used to use that too

        networking.nftables.enable = true;
        networking.firewall = {
          # enable = false;
          allowedTCPPorts = [ ];
          allowedUDPPorts = [ ];
        };

        # fix ssh for uv
        systemd.tmpfiles.rules = [
          "L /etc/ssl/cert.pem - - - - /etc/ssl/certs/ca-bundle.crt"
        ];

        users.defaultUserShell = pkgs.zsh;

        # compose key
        services.xserver.xkb.options = "terminate:ctrl_alt_bksp,compose:ralt";

        # ssh
        services.openssh = {
          enable = true;
          settings = {
            PasswordAuthentication = false;
            KbdInteractiveAuthentication = false;
            # PermitRootLogin = "yes";
          };
        };
        services.fail2ban = {
          enable = true;
          ignoreIP = [
            "10.0.0.0/8"
            "172.16.0.0/12"
            "192.168.0.0/16"
          ];
        };

        # for debugging
        services.nixseparatedebuginfod2 = {
          enable = true;
          substituters = [
            "local:"
            "https://cache.nixos.org"
            "https://nix-community.cachix.org"
            "https://numtide.cachix.org"
            "https://fenix.cachix.org"
            "https://niri.cachix.org"
            "https://cache.lantian.pub/lantian"
          ];
        };

        # i dont have a server for wg so...
        services.tailscale = {
          enable = true;
          openFirewall = true;
        };
        systemd.services.tailscaled.serviceConfig.Environment = [
          "TS_DEBUG_FIREWALL_MODE=nftables"
        ];
        networking.firewall.trustedInterfaces = [
          "tailscale0"
          "sing0"
        ];

        services.cloudflare-warp.enable = true;

        # appimage
        programs.appimage = {
          enable = true;
          binfmt = true;
        };
      };

    darwin = {
      imports = [
        inputs.srvos.darwinModules.common
      ];

      # TODO move this to home manager once they support it
      system.defaults = {
        NSGlobalDomain = {
          AppleShowAllExtensions = true; # show all file extensions
        };

        CustomUserPreferences = {
          "com.apple.finder" = {
            ShowExternalHardDrivesOnDesktop = false;
            ShowHardDrivesOnDesktop = false;
            ShowMountedServersOnDesktop = false;
            ShowRemovableMediaOnDesktop = false;
          };
          "com.apple.desktopservices" = {
            # avoid creating .DS_Store files on network or usb volumes
            DSDontWriteNetworkStores = true;
            DSDontWriteUSBStores = true;
          };
          "com.apple.AdLib" = {
            allowApplePersonalizedAdvertising = false; # why not
          };
          "com.apple.TimeMachine".DoNotOfferNewDisksForBackup = true;
          "com.apple.ImageCapture".disableHotPlug = true;
        };
      };

      security.pam.services.sudo_local.touchIdAuth = true;

      # TODO remove this upon removing system.defaults
      system.primaryUser = "qiront";

      homebrew = {
        enable = true;
        enableBashIntegration = true;
        enableZshIntegration = true;
        user = "qiront";
        # software that can't update itself.
        # giving the ablitity to self update is usually more efficient,
        # tho some software is not able to do so.
        brews = [
          "pinentry-mac"
        ];
        casks = [
          "android-platform-tools" # adb stuff, tho it doesn't bind to path, probably'll do it later
          "battery"
          "calibre"
          "ghostty"
          "google-chrome" # keystone sucks
          "gpgfrontend"
          "iina" # video player, tho i usually use vlc
          "macfuse"
          "music-decoy"
          "sshfs-mac"
          "ungoogled-chromium"
          "utm"
        ];
      };
    };

    provides.to-users =
      { user, ... }:
      {
        includes = [
          den.aspects.profile.base-home
          (den.aspects.${user.name}.profile.base or { })
        ];
      };
  };

  den.aspects.profile.base-home = {
    includes = with den.aspects; [
      nh
      nix-index
    ];

    homeManager =
      { host, ... }:
      {
        # let home-manager install and manage itself
        programs.home-manager.enable = true;

        # https://github.com/NixOS/nixpkgs/issues/224525
        xdg.enable = true;

        # would prevent conflicts with kde
        fonts.fontconfig.enable = !(host ? hasAspect && host.hasAspect den.aspects.kde);
      };
  };
}
