{ den, ... }:
{
  den.aspects.profile.personal = {
    includes = with den.aspects; [
      profile.base

      docker
    ];

    nixos =
      { pkgs, ... }:
      {
        # SUID wrapper, not sure if i need this, but just to not bother my future self
        programs.mtr.enable = true;
        programs.gnupg.agent = {
          enable = true;
          enableSSHSupport = true;
        };

        # compatibility
        programs.nix-ld = {
          enable = true;
          # Add any missing dynamic libraries for unpackaged programs
          # here, NOT in environment.systemPackages
          libraries = with pkgs; [
            (runCommand "steamrun-lib" { } "mkdir $out; ln -s ${steam-run.fhsenv}/usr/lib64 $out/lib")
          ];
        };
      };

    # every user on the host gets their own `profile.personal` home
    provides.to-users =
      { host, user, ... }:
      {
        includes = [
          (den.aspects.${user.name}.profile.personal or { })
        ];
      };
  };
}
