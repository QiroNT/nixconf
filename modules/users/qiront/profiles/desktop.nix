{ den, lib, ... }:
{
  den.aspects.qiront.profile.desktop.includes = with den.aspects.qiront; [
    ghostty
    mime
    paneru
  ];

  den.aspects.qiront.profile.desktop.homeManager =
    { host, pkgs, ... }:
    {
      imports = [
        (lib.optionalAttrs (host.class == "nixos") {
          home.packages = with pkgs; [
            # apps
            audacity
            bitwarden-desktop
            # bottles
            filezilla
            # gale
            gimp
            gparted
            heroic
            inkscape-with-extensions
            jetbrains.idea
            monero-gui
            obsidian
            piper
            protonplus
            qbittorrent
            r2modman
            signal-desktop
            syncplay
            telegram-desktop
            ventoy-full
            vesktop
            vlc
            zed-editor
          ];

          programs = {
            # the linux browser (TM)
            firefox = {
              enable = true;
              package = pkgs.firefox-devedition;
            };

            # i'd rather like to configure in vscode and use config sync,
            # since changes are mostly gui based
            vscode.enable = true;

            # player for things that vlc can't
            mpv.enable = true;

            # recording tool (lol)
            obs-studio.enable = true;
          };

          services = {
            kdeconnect.enable = true;
          };
        })

        (lib.optionalAttrs (host.class == "darwin") {

        })
      ];
    };
}
