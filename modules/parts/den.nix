{ inputs, den, ... }:
{
  imports = [ inputs.den.flakeModule ];

  den.schema.user.classes = [ "homeManager" ];

  den.schema.host.includes = [ den.batteries.user-aspects ];

  den.default.includes = [ den.batteries.inputs' ];
}
