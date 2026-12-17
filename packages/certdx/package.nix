{
  buildGo127Module,
  fetchFromGitHub,
  ...
}:
let
  buildExec =
    exec: vendorHash:
    buildGo127Module rec {
      pname = "certdx-${exec}";
      version = "0.10.0";

      src = fetchFromGitHub {
        owner = "ParaParty";
        repo = "certdx";
        rev = "v${version}";
        sha256 = "sha256-cExOru5bIP8UTNz41yzJgfkCFIowk+53gtE/Qf9Z7MA=";
      };

      env = {
        CGO_ENABLED = 0;
        GOWORK = "off";
      };

      ldflags = [
        "-s"
        "-w"
        "-X main.buildTag=v${version}"
        "-X main.buildDate=1970-01-01T00:00:00Z"
      ];

      modRoot = "./exec/${exec}";
      subPackages = [ "." ];
      inherit vendorHash;

      postInstall = ''
        mv $out/bin/${exec} $out/bin/certdx-${exec};
      '';
    };
in
{
  client = buildExec "client" "sha256-xgo5WXmm/EG4Ua0C3rLRRXouwAnCCnT8JpW/MtLkRB8=";
  server = buildExec "server" "sha256-GxsqP3LV5rkni8LnvLfZ84G5JO5QD6hmHeUwPDzbzAc=";
  tools = buildExec "tools" "sha256-miA2WSdTVpEMKxcKl5INDJgE/v5JWC74a4POBURwVD4=";
}
