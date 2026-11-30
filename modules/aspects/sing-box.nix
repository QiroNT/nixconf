{ lib, ... }:
{
  den.aspects.sing-box.nixos =
    { ... }:
    {
      services.sing-box.enable = true;
      systemd.services.sing-box.wantedBy = lib.mkForce [ ];
    };
}
