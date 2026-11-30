{ inputs, self, ... }:
{
  den.aspects.sops = {
    nixos.imports = [ inputs.sops-nix.nixosModules.sops ];
    darwin.imports = [ inputs.sops-nix.darwinModules.sops ];

    os.sops = {
      defaultSopsFile = "${self}/secrets/common.yaml";
      age.keyFile = "/var/lib/sops-nix/keys.txt";
    };
  };
}
