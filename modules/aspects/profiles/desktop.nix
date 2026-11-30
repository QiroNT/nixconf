{ inputs, den, ... }:
{
  den.aspects.profile.desktop = {
    includes = with den.aspects; [
      profile.base

      fonts
      niri
      pipewire
      sunshine
    ];

    nixos =
      { pkgs, ... }:
      {
        imports = [
          inputs.srvos.nixosModules.desktop
        ];

        fonts.fontDir.enable = true;

        i18n.inputMethod = {
          enable = true;
          type = "fcitx5";
          fcitx5 = {
            waylandFrontend = true;
            addons = with pkgs; [ fcitx5-rime ];
          };
        };

        # printing
        services.printing.enable = true;

        # the app that maximizes my retention
        programs.steam.enable = true;
        hardware.graphics.enable32Bit = true;

        # controller
        # hardware.xone.enable = true;
        hardware.xpadneo.enable = true;

        # mouse config (piper)
        services.ratbagd.enable = true;

        # tui boot log
        services.bootvine.enable = true;
      };

    darwin = {
      imports = [
        inputs.srvos.darwinModules.desktop
      ];
    };

    # every user on the host gets their own `profile.desktop` home
    provides.to-users =
      { host, user, ... }:
      {
        includes = [
          (den.aspects.${user.name}.profile.desktop or { })
        ];
      };
  };
}
