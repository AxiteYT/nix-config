{
  config,
  inputs,
  pkgs,
  ...
}:
let
  gateway = config.services.openclaw-gateway;
  tokenFile = "${gateway.stateDir}/gateway-token";
in
{
  imports = [ inputs.nix-openclaw.nixosModules.openclaw-gateway ];

  services.openclaw-gateway = {
    enable = true;
    package = inputs.nix-openclaw.packages.${pkgs.stdenv.hostPlatform.system}.openclaw-gateway;
    environment.OPENCLAW_NIX_MODE = "1";
    config = {
      gateway = {
        mode = "local";
        bind = "loopback";
        auth = {
          mode = "token";
          token = {
            source = "file";
            provider = "gateway";
            id = "value";
          };
        };
      };
      secrets.providers.gateway = {
        source = "file";
        path = tokenFile;
        mode = "singleValue";
      };
    };
  };

  environment.systemPackages = [ gateway.package ];

  systemd.services.openclaw-gateway = {
    restartTriggers = [ config.environment.etc."openclaw/openclaw.json".source ];
    preStart = ''
      if [ ! -s "${tokenFile}" ]; then
        tmp=$(mktemp "${tokenFile}.XXXXXX")
        trap 'rm -f "$tmp"' EXIT
        ${pkgs.openssl}/bin/openssl rand -hex 32 > "$tmp"
        mv -T "$tmp" "${tokenFile}"
      fi
    '';
    serviceConfig = {
      UMask = "0077";
      NoNewPrivileges = true;
      ProtectHome = true;
      PrivateTmp = true;
    };
  };
}
