{ config, pkgs, ... }:
let
  mediaPath = config.axite.mediaLibrary.mountPoint;
  jellyfinHost = "jellyfin.${config.networking.domain}";
  jellyfinStateDir = "/var/lib/jellyfin";
in
{
  services.jellyfin = {
    enable = true;
    openFirewall = true;

    dataDir = jellyfinStateDir;
    configDir = "${jellyfinStateDir}/config";
    cacheDir = "/var/cache/jellyfin";
    logDir = "/var/log/jellyfin";

    forceEncodingConfig = true;

    hardwareAcceleration = {
      enable = true;
      type = "qsv";
      device = "/dev/dri/renderD128";
    };

    transcoding = {
      enableHardwareEncoding = true;

      hardwareDecodingCodecs = {
        # Enabled
        h264 = true;
        hevc = true;
        hevc10bit = true;
        mpeg2 = true;
        vp9 = true;
        av1 = true;
        hevcRExt10bit = true;
        hevcRExt12bit = true;

        # Arc Alchemist does not provide hardware decoders for these codecs.
        vc1 = false;
        vp8 = false;
      };

      hardwareEncodingCodecs = {
        hevc = true;
        av1 = true;
      };

      # Arc Alchemist supports only the low-power (VDEnc/HuC) encode path.
      enableIntelLowPowerEncoding = true;

      enableToneMapping = true;
      enableSubtitleExtraction = true;
      throttleTranscoding = true;
    };
  };

  users.groups.baitai = { };
  users.users.jellyfin.extraGroups = [
    "baitai"
    "render"
    "video"
  ];

  systemd.services.jellyfin = {
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    unitConfig.RequiresMountsFor = mediaPath;
    path = [ pkgs.jellyfin-ffmpeg ];
  };

  networking.firewall.allowedTCPPorts = [
    80
  ];

  services.nginx = {
    enable = true;
    recommendedGzipSettings = true;
    recommendedOptimisation = true;
    recommendedProxySettings = true;

    virtualHosts.${jellyfinHost} = {
      locations."/" = {
        proxyPass = "http://127.0.0.1:8096";
        proxyWebsockets = true;
        extraConfig = ''
          client_max_body_size 20M;
          proxy_buffering off;
        '';
      };
    };
  };
}
