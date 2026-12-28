{ config, ... }:
let
  mount = config.axite.mediaLibrary.mountPoint;
  books = "${mount}/Books";
  complete = "${mount}/Downloads/complete";
  storage.unitConfig.RequiresMountsFor = [ mount ];
  container = name: id: port: {
    environment = {
      PUID = toString id;
      PGID = toString id;
      TZ = config.time.timeZone;
      UMASK = "022";
    };
    ports = [ "127.0.0.1:${port}:${port}" ];
    volumes = [ "/var/lib/${name}:/config" ];
  };
  manga = container "tankarr" 2801 "8787";
  comics = container "mylar3" 2802 "8090";
in
{
  # Keep databases and credentials local. Only libraries and completed downloads use NFS.
  systemd.tmpfiles.rules = [
    "d /var/lib/tankarr 0700 2801 2801 -"
    "d /var/lib/mylar3 0700 2802 2802 -"
  ];

  virtualisation.oci-containers = {
    backend = "podman";
    containers = {
      tankarr = manga // {
        image = "ghcr.io/renzodef/tankarr@sha256:8f4976fde46492330d85f41ee02da620f208a43f42cd20d0c6ae120b613e18b7";
        environment = manga.environment // {
          TANKARR_AUTH_REQUIRED_FOR_LOCAL = "true";
          TANKARR_PROWLARR_URL = "http://10.10.30.85:9696";
          TANKARR_SABNZBD_URL = "http://10.10.40.10:8080";
          TANKARR_SABNZBD_CATEGORY = "tankarr";
          TANKARR_USENET_DOWNLOAD_DIR = "/usenet";
          TANKARR_SABNZBD_COMPLETE_PATH = "/volume3/Baitai/Downloads/complete/manga";
        };
        volumes = manga.volumes ++ [
          "${books}/Manga:/library"
          "${complete}/manga:/usenet:ro"
        ];
      };
      mylar3 = comics // {
        image = "ghcr.io/linuxserver/mylar3@sha256:14edec2bf3f3ee2c074452f64fc40926666d0474b3d9b30e860b5616eeaf5bb8";
        volumes = comics.volumes ++ [
          "${books}/Comics:/comics"
          "${complete}/books:/downloads"
        ];
      };
    };
  };

  systemd.services.podman-tankarr = storage;
  systemd.services.podman-mylar3 = storage;
}
