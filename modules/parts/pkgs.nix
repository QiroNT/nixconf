{
  lib,
  inputs,
  self,
  ...
}:
let
  nixpkgsArgs = {
    config = {
      allowUnfree = true;
      allowInsecurePredicate =
        pkg:
        builtins.elem (lib.getName pkg) [
          "ventoy"
          "electron"
        ];
    };
    overlays = [
      self.overlays.default
      inputs.nur.overlays.default
      inputs.llm-agents.overlays.shared-nixpkgs
      inputs.nix-cachyos-kernel.overlays.pinned
    ];
  };
in
{
  den.aspects.nixpkgs.os.nixpkgs = nixpkgsArgs;

  den.schema.home =
    { home, ... }:
    {
      pkgs = import inputs.nixpkgs ({ inherit (home) system; } // nixpkgsArgs);
    };

  perSystem =
    { system, ... }:
    {
      _module.args.pkgs = import inputs.nixpkgs ({ inherit system; } // nixpkgsArgs);
    };
}
