{ config, lib, ... }:
let
  cfg = config.axite.mediaLibrary;
in
{
  options.axite.mediaLibrary.mountPoint = lib.mkOption {
    type = lib.types.strMatching "/[^[:space:]]+";
    default = "/media/Baitai";
    description = "Absolute mount path used by the media library and its consumers.";
  };

  config.fileSystems.${cfg.mountPoint} = {
    device = "10.10.40.10:/volume3/Baitai";
    fsType = "nfs";
    options = [
      "nfsvers=4.1"
      "nconnect=4"
      "_netdev"
      "x-systemd.automount"
      "noatime"
    ];
  };
}
