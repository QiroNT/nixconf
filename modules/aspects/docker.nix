{ ... }:
{
  den.aspects.docker.nixos =
    { ... }:
    {
      virtualisation.docker = {
        enable = true;
        storageDriver = "btrfs";
      };
    };
}
