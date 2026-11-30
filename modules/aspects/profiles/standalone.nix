{ den, ... }:
{
  den.schema.home.includes = [ den.aspects.profile.standalone ];

  den.aspects.profile.standalone = {
    includes = [
      den.batteries.define-user
    ]
    ++ (with den.aspects; [
      profile.base-home

      nix
      stylix
    ]);

    homeManager =
      { pkgs, lib, ... }:
      {
        # environment integration for non-NixOS distros
        targets.genericLinux.enable = lib.mkDefault pkgs.stdenv.hostPlatform.isLinux;
      };
  };
}
