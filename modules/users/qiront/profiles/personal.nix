{ self, den, ... }:
{
  den.aspects.qiront.profile.personal.includes = with den.aspects.qiront; [
    devtools
  ];

  # private npm registry
  den.aspects.qiront.profile.personal.nixos = {
    sops.secrets."personal/npm/npmrc" = {
      sopsFile = "${self}/secrets/personal.yaml";
      path = "/home/qiront/.npmrc";
      owner = "qiront";
    };
    sops.secrets."personal/npm/yarnrc" = {
      sopsFile = "${self}/secrets/personal.yaml";
      path = "/home/qiront/.yarnrc.yml";
      owner = "qiront";
    };
  };
}
