{ ... }:
{
  den.aspects.kernel-latest.nixos =
    { pkgs, ... }:
    {
      boot.kernelPackages = pkgs.linuxPackages_latest;
    };
}
