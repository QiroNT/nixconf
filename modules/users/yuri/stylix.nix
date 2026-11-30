{ inputs, ... }:
{
  den.aspects.yuri.stylix.homeManager =
    { ... }:
    {
      stylix = {
        base16Scheme = "${inputs.tt-schemes}/base16/monokai.yaml";
        targets.vscode.enable = false;
      };
    };
}
