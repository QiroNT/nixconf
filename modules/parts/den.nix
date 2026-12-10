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

  den.default.includes = [ den.batteries.inputs' ];
}
