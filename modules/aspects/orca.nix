{ ... }:
{
  den.aspects.orca.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      user = config.users.users.qiront;
      port = 6768;
    in
    {
      environment.systemPackages = with pkgs.llm-agents; [
        orca

        antigravity-cli
        claude-code
        codex
        dsh
      ];

      systemd.services.orca = {
        description = "Orca server";
        wantedBy = [ "multi-user.target" ];
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];

        environment = {
          PATH = lib.mkForce (
            lib.concatStringsSep ":" [
              "/run/wrappers/bin"
              "${user.home}/.nix-profile/bin"
              "/etc/profiles/per-user/${user.name}/bin"
              "/run/current-system/sw/bin"
            ]
          );
          SHELL = lib.getExe config.users.defaultUserShell;
        };

        serviceConfig = {
          User = user.name;
          WorkingDirectory = user.home;
          ExecStart = "${lib.getExe pkgs.llm-agents.orca} serve --supervise --no-pairing --bind 127.0.0.1 --port ${toString port}";
          Restart = "on-failure";
          RestartSec = 5;
          KillMode = "process";
        };
      };
    };
}
