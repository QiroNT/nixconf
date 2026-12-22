{ self, config, ... }:
{
  sops.secrets."chinos-hlb24/forgejo/runner-token" = {
    owner = config.users.users.qiront.name;
    group = config.users.users.qiront.group;
    sopsFile = "${self}/secrets/chinos-hlb24.yaml";
  };
}
