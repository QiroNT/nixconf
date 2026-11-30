{
  inputs,
  den,
  lib,
  ...
}:
{
  imports = [ inputs.den.flakeModule ];

  den.schema.user.classes = [ "homeManager" ];

  den.schema.host.includes = [ den.batteries.user-aspects ];

  den.schema.host.imports = [
    (
      { config, ... }:
      {
        options = {
          isLinux = lib.mkOption {
            type = lib.types.bool;
            readOnly = true;
            default = lib.hasSuffix "-linux" config.system;
          };

          isDarwin = lib.mkOption {
            type = lib.types.bool;
            readOnly = true;
            default = lib.hasSuffix "-darwin" config.system;
          };
        };
      }
    )
  ];

  # synthetic host doesn't have schema for some reason
  den.schema.home.imports = [
    (
      { config, ... }:
      {
        host =
          lib.mkIf (config.hostName != null && !(den.hosts.${config.system} or { }) ? ${config.hostName})
            {
              name = config.hostName;
              inherit (config) system;
              isLinux = lib.hasSuffix "-linux" config.system;
              isDarwin = lib.hasSuffix "-darwin" config.system;
            };
      }
    )
  ];

  den.default.includes = [ den.batteries.inputs' ];
}
