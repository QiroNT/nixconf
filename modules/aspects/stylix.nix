{ inputs, den, ... }:
let
  theme = {
    enable = true;
    polarity = "dark";
    base16Scheme = "${inputs.tt-schemes}/base16/catppuccin-mocha.yaml";
  };

  linuxTheme = pkgs: {
    icons = {
      enable = true;
      package = pkgs.papirus-icon-theme;
      light = "Papirus-Light";
      dark = "Papirus-Dark";
    };

    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 20;
    };

    fonts = {
      serif = {
        package = pkgs.noto-fonts;
        name = "Noto Serif";
      };
      sansSerif = {
        package = pkgs.geist-font;
        name = "Geist";
      };
      monospace = {
        package = pkgs.monaspace;
        name = "Monaspace Neon NF";
      };
      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
      sizes = {
        applications = 10;
      };
    };
  };
in
{
  den.aspects.stylix = {
    includes = with den.aspects; [
      stylix.home-standalone
    ];

    os.stylix = theme;

    nixos =
      { pkgs, ... }:
      {
        imports = [ inputs.stylix.nixosModules.stylix ];

        stylix = linuxTheme pkgs;
      };

    darwin = {
      imports = [ inputs.stylix.darwinModules.stylix ];
    };

  };

  den.aspects.stylix.home-standalone =
    { home, ... }:
    {
      homeManager =
        { lib, pkgs, ... }:
        {
          imports = [ inputs.stylix.homeModules.stylix ];

          stylix = lib.mkMerge [
            theme
            (lib.mkIf pkgs.stdenv.hostPlatform.isLinux (linuxTheme pkgs))
          ];
        };
    };
}
