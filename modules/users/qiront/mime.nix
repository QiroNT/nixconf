{ lib, ... }:
{
  den.aspects.qiront.mime.homeManager =
    {
      host,
      config,
      pkgs,
      ...
    }:
    lib.optionalAttrs (host.class == "nixos") {
      xdg.mimeApps = {
        enable = true;
        defaultApplicationPackages = with pkgs; [
          nomacs
          kdePackages.ark
          nautilus

          telegram-desktop
          vesktop
          bitwarden-desktop

          config.programs.firefox.package
          zed-editor
        ];
        defaultApplications = { };
      };
    };
}
